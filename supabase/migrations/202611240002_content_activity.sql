create function public.ssite_app_activity(filters jsonb) returns jsonb
language plpgsql stable security definer set search_path='' as $$
declare
  u public.users := ssite_mobile.actor();
  modules text[];
  today date := (now() at time zone 'Asia/Manila')::date;
  first_day date := coalesce(nullif(filters->>'from','')::date,today-case when filters->>'days'='7' then 6 else 29 end);
  last_day date := coalesce(nullif(filters->>'to','')::date,today);
  page integer := greatest(1,least(100000,coalesce((filters->>'page')::int,1)));
  oldest boolean := coalesce(filters->>'sort'='oldest',false);
  result jsonb;
begin
  select array_agg(m) into modules from unnest(ssite_mobile.modules()) m where ssite_mobile.allowed(u,m);
  perform ssite_mobile.check_ok(modules is not null,'No workspace access.');
  perform ssite_mobile.check_ok(first_day<=last_day,'End date must follow the start date.');
  perform ssite_mobile.check_ok(nullif(filters->>'post','') is null or nullif(filters->>'module','') is not null,'Choose a module when filtering by post ID.');
  with posts as (
    select p.module, (record->>'id')::int id, record, a.name
    from ssite_mobile.posts p left join public.users a on a.id=(record->>'created_by_user_id')::int
    where ssite_mobile.editable(u,p.module,record)
      and (nullif(filters->>'module','') is null or p.module=filters->>'module')
      and (nullif(filters->>'post','') is null or record->>'id'=filters->>'post')
  ), events(module,id,title,actor,action,occurred_at,event_id,reason) as (
    select module,id,record->>'title',name,'posted',(record->>'created_at')::timestamp,0::bigint,null::text from posts
    union all
    select p.module,p.id,e.post_title,e.reviewer_name,e.decision,e.created_at,e.id,e.reason
    from posts p join public.content_review_events e on e.post_id=p.id and e.post_type=ssite_mobile.kind(p.module)
    union all
    select p.module,p.id,p.record->>'title',v.editor_name,'edited',v.created_at,v.id,null
    from posts p join public.content_versions v on v.post_id=p.id and v.post_type=ssite_mobile.kind(p.module) where v.kind='edited'
  ), ordered as (
    select *,row_number() over(order by case when oldest then occurred_at end asc,
      case when not oldest then occurred_at end desc,module,id,action,event_id) seq
    from events where occurred_at >= first_day and occurred_at < last_day+1
      and (nullif(filters->>'action','') is null or action=filters->>'action')
      and position(lower(trim(coalesce(filters->>'q',''))) in lower(title))>0
  )
  select jsonb_build_object('modules',modules,'page',page,'more',exists(select from ordered where seq>page*25),
    'rows',coalesce(jsonb_agg(to_jsonb(x)-'seq' order by seq),'[]'::jsonb))
  into result from ordered x where seq between (page-1)*25+1 and page*25;
  return result;
end $$;
revoke all on function public.ssite_app_activity(jsonb) from public,anon;
grant execute on function public.ssite_app_activity(jsonb) to authenticated;

create function public.ssite_app_notification_counts() returns jsonb
language sql stable security definer set search_path='' as $$
  with unread as (
    select n.data::jsonb d from public.notifications n, ssite_mobile.actor() u
    where n.notifiable_id=u.id and n.notifiable_type=E'App\\Models\\User' and n.read_at is null
  )
  select jsonb_build_object('total',count(*),
    'discover',count(*) filter (where d->>'type'='published' and d->>'post_type' in ('article','activity','achievement')),
    'documents',count(*) filter (where d->>'type'='published' and d->>'post_type'='document'),
    'transparency',count(*) filter (where d->>'type'='published' and d->>'post_type'='liquidation'))
  from unread
$$;
revoke all on function public.ssite_app_notification_counts() from public,anon;
grant execute on function public.ssite_app_notification_counts() to authenticated;
