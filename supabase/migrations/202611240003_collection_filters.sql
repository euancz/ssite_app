create or replace function ssite_mobile.feed(u public.users,m text,q jsonb) returns jsonb language sql stable set search_path='' as $$
 with opts as(select greatest(1,least(100000,coalesce((q->>'page')::integer,1))) page,
 greatest(1,least(50,coalesce((q->>'per_page')::integer,10))) size),
 visible as(select p.module,p.record r,coalesce(a.name,'Former member') author,a.role author_role,
 coalesce(p.record->>'activity_date',p.record->>'achievement_date',p.record->>'report_date',p.record->>'created_at') event_date
 from ssite_mobile.posts p left join public.users a on a.id=(p.record->>'created_by_user_id')::int
 where ssite_mobile.live(p.record) and (p.module=m or m='discover' and p.module in ('articles','activities','achievements') and coalesce(nullif(q->>'type',''),'all') in ('all',p.module))),
 filtered as(select * from visible where
 (coalesce(q->>'q','')='' or case when q->>'global'='1' then not exists (
   select from regexp_split_to_table(lower(trim(q->>'q')), '\s+') word
   where position(word in lower(concat_ws(' ',r->>'title',r->>'content',r->>'description',author,r->>'category',r->>'location',r->>'awardee',r->>'academic_year',event_date)))=0
 ) else concat_ws(' ',r->>'title',r->>'content',r->>'description',author,r->>'category',r->>'location',r->>'awardee') ilike '%'||(q->>'q')||'%' end)
 and (coalesce(q->>'category','')='' or r->>'category'=q->>'category')
 and (coalesce(q->>'semester','')='' or r->>'semester'=q->>'semester')
 and (coalesce(q->>'academic_year','')='' or coalesce(nullif(r->>'academic_year',''),'unassigned')=q->>'academic_year')
 and (coalesce(q->>'event','')='' or r->>'title'=q->>'event')
 and (case q->>'timeframe' when 'upcoming' then (r->>'activity_date')::date >= (now() at time zone 'Asia/Manila')::date
      when 'past' then (r->>'activity_date')::date < (now() at time zone 'Asia/Manila')::date else true end)
 and (coalesce(q->>'year','')='' or left(event_date,4)=q->>'year')
 and (r->>'created_at')::timestamp >= case q->>'period' when 'week' then now()-interval '7 days' when 'month' then now()-interval '1 month' when 'year' then now()-interval '1 year' else '-infinity'::timestamptz end),
 sorted as(select *,row_number() over(order by
 case when q->>'sort'='title' then r->>'title' end asc,
 case when q->>'sort'='amount_high' then (r->>'amount')::numeric end desc nulls last,
 case when q->>'sort'='amount_low' then (r->>'amount')::numeric end asc nulls last,
 case when q->>'sort'='event_soonest' then r->>'activity_date' end asc nulls last,
 case when q->>'sort'='report_soonest' then event_date end asc nulls last,
 case when q->>'sort' in ('event_latest','report_latest') then event_date end desc nulls last,
 case when q->>'sort'='oldest' then r->>'created_at' end asc,
 case when q->>'sort' in ('liked','popular','most_liked') then (r->>'like_count')::int end desc,
 case when q->>'sort' in ('viewed','most_viewed') then (r->>'view_count')::int end desc,
 r->>'created_at' desc,module,(r->>'id')::int desc) seq from filtered),
 slice as(select * from sorted order by seq limit (select size from opts) offset(select (page-1)*size from opts)),
 totals as(select count(*) n from filtered)
 select jsonb_build_object('data',coalesce((select jsonb_agg((r-'created_by_user_id'-'reviewed_by_user_id'-'rejection_reason'-'reviewed_at')||
 jsonb_build_object('module',module,'author',author,'author_role',author_role,'date',event_date,'description',coalesce(r->>'content',r->>'description',''),
 'view_count',case when cfg.views then r->'view_count' end,'like_count',case when cfg.likes then r->'like_count' end,
 'liked_by_viewer',exists(select from public.post_likes l where l.post_type=ssite_mobile.kind(module) and l.post_id=(r->>'id')::int and l.user_id=u.id),
 'url',nullif(rtrim(cfg.website_url,'/'),'')||'/'||case when module='liquidations' then 'liquidation' else module end||'/'||(r->>'id')) order by seq) from slice cross join ssite_mobile.settings cfg),'[]'::jsonb),
 'meta',jsonb_build_object('current_page',page,'last_page',greatest(1,ceil(n::numeric/size)),'total',n,'filters',
 case when q->>'facets'='0' then '{}'::jsonb else jsonb_build_object(
 'engagement',(select to_jsonb(array_remove(array[case when likes then 'liked' end,case when views then 'viewed' end],null)) from ssite_mobile.settings),
 'event',(select coalesce(jsonb_agg(distinct r->>'title' order by r->>'title'),'[]') from visible where module='liquidations'),
 'category',(select coalesce(jsonb_agg(distinct r->>'category' order by r->>'category') filter(where nullif(r->>'category','') is not null),'[]') from visible),
 'year',(select coalesce(jsonb_agg(distinct left(event_date,4) order by left(event_date,4) desc),'[]') from visible),
 'semester',(select coalesce(jsonb_agg(distinct r->>'semester') filter(where r->>'semester' is not null),'[]') from visible),
 'academic_year',(select coalesce(jsonb_agg(distinct r->>'academic_year') filter(where r->>'academic_year' is not null),'[]') from visible)) end)) from opts,totals
$$;
