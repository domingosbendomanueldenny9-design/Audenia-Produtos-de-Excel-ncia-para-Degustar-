-- Audenia Produtos: keep the SECURITY DEFINER admin predicate outside exposed API schemas.
-- This helper is called by RLS policies and by the WhatsApp order registration RPC.
create schema if not exists private;

create or replace function private.is_audenia_produtos_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $function$
  select exists (
    select 1
    from audenia_produtos.administradores a
    where a.user_id = (select auth.uid())
      and a.ativo = true
  );
$function$;

revoke all on function private.is_audenia_produtos_admin() from public, anon;
grant usage on schema private to authenticated;
grant execute on function private.is_audenia_produtos_admin() to authenticated;

do $block$
declare
  p record;
begin
  for p in
    select tablename, policyname, cmd
    from pg_policies
    where schemaname = 'audenia_produtos'
      and (
        coalesce(qual, '') like '%audenia_produtos.is_admin()%'
        or coalesce(with_check, '') like '%audenia_produtos.is_admin()%'
      )
  loop
    if p.cmd <> 'INSERT' then
      execute format(
        'alter policy %I on audenia_produtos.%I using (private.is_audenia_produtos_admin())',
        p.policyname, p.tablename
      );
    end if;
    if p.cmd <> 'SELECT' then
      execute format(
        'alter policy %I on audenia_produtos.%I with check (private.is_audenia_produtos_admin())',
        p.policyname, p.tablename
      );
    end if;
  end loop;
end;
$block$;

do $block$
declare
  old_def text;
begin
  select pg_get_functiondef('audenia_produtos.registar_encomenda_whatsapp(text,jsonb)'::regprocedure)
    into old_def;
  old_def := replace(old_def, 'audenia_produtos.is_admin()', 'private.is_audenia_produtos_admin()');
  execute old_def;
end;
$block$;

-- Keep the legacy exposed helper non-callable over the Data API.
revoke all on function audenia_produtos.is_admin() from public, anon, authenticated;
