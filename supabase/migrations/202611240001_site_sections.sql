-- Run after the CMS migration that creates public.site_sections.
create function public.ssite_app_sections() returns jsonb
language sql stable security definer set search_path='' as $$
  select coalesce(jsonb_object_agg(section, jsonb_build_object('content',content,'revision',revision)), '{}')
  from public.site_sections
  where section like 'landing-%' or section='policies' or (ssite_mobile.actor()).id is not null
$$;
revoke all on function public.ssite_app_sections() from public;
grant execute on function public.ssite_app_sections() to anon, authenticated;

create function public.ssite_app_save_section(section_key text, expected_revision integer, fields jsonb)
returns jsonb language plpgsql security definer set search_path='' as $$
declare
  u public.users := ssite_mobile.actor();
  allowed jsonb := $catalog${
  "landing-welcome": [
    "mascot_description",
    "eyebrow",
    "headline",
    "accent_heading",
    "description",
    "sign_in_button",
    "mobile_button",
    "account_note",
    "explore_link",
    "poster_name_line_one",
    "poster_name_line_two",
    "poster_initials",
    "motto_line_one",
    "motto_line_two",
    "campus_initials",
    "campus_program",
    "caption",
    "campus_name",
    "campus_description",
    "poster_logo_image",
    "mascot_image",
    "campus_logo_image"
  ],
  "landing-community": [
    "heading",
    "introduction",
    "articles_title",
    "articles_description",
    "activities_title",
    "activities_description",
    "documents_title",
    "documents_description",
    "transparency_title",
    "transparency_description"
  ],
  "landing-app": [
    "download_url",
    "heading",
    "description",
    "stories_feature",
    "records_feature",
    "officers_feature",
    "download_button",
    "installation_note",
    "unavailable_button",
    "browser_note",
    "browser_link",
    "preview_initials",
    "preview_eyebrow",
    "preview_title",
    "preview_accent",
    "preview_heading",
    "discover_label",
    "documents_label",
    "transparency_label",
    "home_label",
    "about_label",
    "preview_caption",
    "preview_logo_image",
    "preview_mascot_image"
  ],
  "landing-getting-started": [
    "eyebrow",
    "heading",
    "introduction",
    "account_heading",
    "account_instructions",
    "profile_heading",
    "profile_instructions",
    "browse_heading",
    "browse_instructions"
  ],
  "landing-policies": [
    "eyebrow",
    "heading",
    "introduction",
    "acceptable_use_heading",
    "acceptable_use_text"
  ],
  "landing-join": [
    "heading",
    "description",
    "sign_in_button"
  ],
  "home-banner": [
    "heading",
    "campus",
    "description",
    "browse_button",
    "updates_link",
    "caption",
    "logo_image"
  ],
  "home-welcome": [
    "mascot_description",
    "eyebrow",
    "heading",
    "description",
    "mascot_image"
  ],
  "home-news": [
    "heading"
  ],
  "home-leaders": [
    "heading",
    "description"
  ],
  "home-sponsors": [
    "heading",
    "description"
  ],
  "about": [
    "eyebrow",
    "title",
    "description"
  ],
  "about-mission": [
    "heading",
    "description"
  ],
  "about-vision": [
    "heading",
    "description"
  ],
  "discover": [
    "eyebrow",
    "title",
    "description"
  ],
  "documents": [
    "eyebrow",
    "title",
    "description"
  ],
  "transparency": [
    "register_heading",
    "eyebrow",
    "title",
    "description"
  ],
  "articles": [
    "title",
    "description"
  ],
  "activities": [
    "title",
    "description"
  ],
  "achievements": [
    "title",
    "description"
  ],
  "policies": [
    "page_heading",
    "terms_heading",
    "terms_text",
    "account_security",
    "privacy_heading",
    "account_data",
    "profile_data",
    "privacy_contact",
    "contact_email"
  ],
  "landing-footer": [
    "organization_line_one",
    "organization_line_two",
    "description",
    "contact_heading",
    "address",
    "facebook_label",
    "return_link",
    "organization_logo_image",
    "institute_logo_image",
    "college_logo_image",
    "society_logo_image",
    "map_url",
    "facebook_url",
    "contact_email"
  ],
  "app-footer": [
    "organization_line_one",
    "organization_line_two",
    "description",
    "contact_heading",
    "address",
    "facebook_label",
    "organization_logo_image",
    "institute_logo_image",
    "college_logo_image",
    "society_logo_image",
    "map_url",
    "facebook_url",
    "contact_email"
  ],
  "landing-header": [
    "brand_line_one",
    "brand_line_two",
    "initials",
    "campus",
    "logo_image",
    "community_link",
    "mobile_link",
    "policies_link",
    "sign_in_link"
  ],
  "app-header": [
    "brand_line_one",
    "brand_line_two",
    "initials",
    "campus",
    "logo_image"
  ],
  "navigation": [
    "home",
    "discover",
    "transparency",
    "documents",
    "about"
  ],
  "about-officers": [
    "roster_heading",
    "history_heading"
  ],
  "search": [
    "heading",
    "description",
    "search_label",
    "search_hint"
  ]
}$catalog$::jsonb -> section_key;
  field text;
  val text;
  updates jsonb := '{}';
  previous jsonb;
  uploaded jsonb;
  old_key text;
begin
  perform ssite_mobile.check_ok(u.role='adviser','Adviser access required.');
  perform ssite_mobile.check_ok(allowed is not null and jsonb_typeof(fields)='object','Unknown section.');
  select content::jsonb into previous from public.site_sections where section=section_key for update;
  for field in select jsonb_object_keys(fields) loop
    perform ssite_mobile.check_ok(allowed ? field and jsonb_typeof(fields->field)='string','Unknown field.');
    val := trim(fields->>field);
    if right(field,6)='_image' then
      uploaded := ssite_mobile.claim_file('section/'||section_key||'/'||field,val);
      perform ssite_mobile.check_ok(uploaded is not null,'Select an image.');
    elsif right(field,4)='_url' then
      perform ssite_mobile.check_ok((field='download_url' and val='') or
        (length(val)<=2048 and val ~* '^https?://[^/[:space:]]+[^[:space:]]*$'),'Enter an HTTP or HTTPS URL.');
    elsif field='contact_email' then
      perform ssite_mobile.check_ok(length(val)<=254 and val ~ '^[^@[:space:]]+@[^@[:space:]]+[.][^@[:space:]]+$','Enter an email address.');
    else
      perform ssite_mobile.check_ok(length(val) between 1 and 6000,'Enter text up to 6000 characters.');
    end if;
    updates := updates || jsonb_build_object(field,val);
  end loop;
  if expected_revision=0 then
    insert into public.site_sections(section,content,revision) values(section_key,updates,1) on conflict do nothing;
  else
    update public.site_sections set content=coalesce(previous,'{}')||updates, revision=revision+1
    where section=section_key and revision=expected_revision;
  end if;
  if not found then raise exception 'Another adviser saved this section. Reload before saving.'; end if;
  for field in select jsonb_object_keys(updates) loop
    if right(field,6)='_image' then
      old_key:=previous->>field;
      if not exists(select from public.site_sections s, lateral jsonb_each_text(s.content::jsonb) e where e.value=old_key) then
        perform ssite_mobile.retire(old_key,'site-sections',false);
      end if;
    end if;
  end loop;
  return jsonb_build_object('back','sections');
end $$;
revoke all on function public.ssite_app_save_section(text,integer,jsonb) from public,anon;
grant execute on function public.ssite_app_save_section(text,integer,jsonb) to authenticated;

create function public.ssite_app_section_image(section_key text, field text, encoded text)
returns jsonb language plpgsql security definer set search_path='' as $$
declare
  u public.users := ssite_mobile.actor();
  raw bytea;
  key text;
  bucket text;
begin
  perform ssite_mobile.check_ok(u.role='adviser','Adviser access required.');
  perform ssite_mobile.check_ok(section_key ~ '^[a-z-]{1,50}$' and field ~ '^[a-z_]{1,50}_image$','Unknown image field.');
  perform ssite_mobile.check_ok(length(encoded) between 4 and 5592408,'Choose an image up to 4 MB.');
  raw:=decode(encoded,'base64');
  perform ssite_mobile.check_ok(length(raw)<=4194304 and substring(raw for 3)=decode('ffd8ff','hex'),'Choose a JPEG image.');
  select public_bucket into strict bucket from ssite_mobile.settings;
  perform pg_advisory_xact_lock(hashtextextended(auth.uid()::text,0));
  perform ssite_mobile.check_ok((select count(*)<30 from ssite_mobile.uploads where auth_id=auth.uid() and created_at>now()-interval '1 hour'),'Too many unfinished uploads.');
  key:='site-sections/'||gen_random_uuid()||'.jpg';
  insert into ssite_mobile.uploads(path,bucket,auth_id,purpose,digest,size,mime,original_name)
  values(key,bucket,auth.uid(),'section/'||section_key||'/'||field,md5(raw),length(raw),'image/jpeg','section.jpg');
  return jsonb_build_object('path',key,'bucket',bucket);
end $$;
revoke all on function public.ssite_app_section_image(text,text,text) from public,anon;
grant execute on function public.ssite_app_section_image(text,text,text) to authenticated;

create function public.ssite_app_drafts() returns jsonb language sql stable security definer set search_path='' as $$
  select jsonb_build_object('rows',coalesce(jsonb_agg(jsonb_build_object(
    'id',d.id,'module',d.module,'title',d.payload->>'title','updated_at',d.updated_at
  ) order by d.updated_at desc),'[]')) from public.content_drafts d, ssite_mobile.actor() u
  where d.created_by_user_id=u.id and ssite_mobile.allowed(u,d.module)
$$;
revoke all on function public.ssite_app_drafts() from public,anon;
grant execute on function public.ssite_app_drafts() to authenticated;

create function public.ssite_app_delete_draft(module_key text,draft_key uuid,expected_version integer)
returns jsonb language plpgsql security definer set search_path='' as $$
declare
  u public.users := ssite_mobile.actor();
  deleted public.content_drafts%rowtype;
begin
  perform ssite_mobile.check_ok(ssite_mobile.allowed(u,module_key),'Module access denied.');
  delete from public.content_drafts where id=draft_key and module=module_key
    and created_by_user_id=u.id and lock_version=expected_version returning * into deleted;
  if not found then raise exception 'Draft changed. Reopen it.'; end if;
  perform ssite_mobile.retire(deleted.payload#>>'{attachment,path}','drafts/'||u.id,true);
  return jsonb_build_object('back','drafts');
end $$;
revoke all on function public.ssite_app_delete_draft(text,uuid,integer) from public,anon;
grant execute on function public.ssite_app_delete_draft(text,uuid,integer) to authenticated;
