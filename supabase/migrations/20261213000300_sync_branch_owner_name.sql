begin;
create or replace function public.sync_branch_owner_name(
  p_branch_id bigint, p_owner_token text, p_owner_name text
) returns text
language plpgsql security definer set search_path = ''
as $$
declare
  nickname text := btrim(coalesce(p_owner_name, ''));
begin
  if char_length(nickname) not between 1 and 12 then
    raise exception 'INVALID_OWNER_NAME' using errcode = '22023';
  end if;
  update public.branches as b set owner_name = nickname
    where b.id = p_branch_id and b.owner_token = p_owner_token
      and char_length(p_owner_token) >= 16;
  if not found then
    raise exception 'NOT_BRANCH_OWNER' using errcode = '42501';
  end if;
  return nickname;
end;
$$;
revoke all on function public.sync_branch_owner_name(bigint,text,text) from public;
grant execute on function public.sync_branch_owner_name(bigint,text,text) to anon, authenticated;
notify pgrst, 'reload schema';
commit;
