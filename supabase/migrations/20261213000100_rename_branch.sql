begin;

create or replace function public.rename_branch(
  p_branch_id bigint, p_owner_token text, p_old_name text, p_new_name text
) returns text
language plpgsql security definer set search_path = ''
as $$
declare
  new_name text := btrim(coalesce(p_new_name, ''));
  current_name text;
begin
  if char_length(new_name) not between 2 and 14 or new_name ~ '[[:cntrl:]]' then
    raise exception 'INVALID_BRANCH_NAME' using errcode = '22023';
  end if;

  select b.name into current_name from public.branches b
    where b.id = p_branch_id and b.owner_token = p_owner_token
      and char_length(p_owner_token) >= 16
    for update;
  if not found then
    raise exception 'NOT_BRANCH_OWNER' using errcode = '42501';
  end if;
  if current_name is distinct from p_old_name or current_name = new_name then
    raise exception 'STALE_OR_UNCHANGED_NAME' using errcode = '22023';
  end if;

  update public.branches set name = new_name where id = p_branch_id;
  return new_name;
end;
$$;

revoke all on function public.rename_branch(bigint,text,text,text) from public;
grant execute on function public.rename_branch(bigint,text,text,text) to anon, authenticated;
notify pgrst, 'reload schema';
commit;
