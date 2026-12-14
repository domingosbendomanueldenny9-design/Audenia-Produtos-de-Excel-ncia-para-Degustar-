-- Registo público e consulta privada de encomendas Audenia Produtos.
-- Os preços são recalculados no servidor a partir do SKU activo.
-- A taxa inicial é fixa em 1.000 Kz; percurso/distância continua sujeito a confirmação.
alter table audenia_produtos.encomendas
  add column if not exists token_acompanhamento uuid not null default pg_catalog.gen_random_uuid();

create or replace function audenia_produtos.criar_encomenda_publica(
  p_nome text,p_telefone text,p_endereco text,p_horario text,p_pagamento text,p_observacoes text,p_itens jsonb
)
returns jsonb language plpgsql security definer set search_path = ''
as $function$
declare
  v_codigo text; v_token uuid; v_id uuid;
  v_subtotal numeric := 0; v_entrega numeric := 1000; v_total numeric;
  v_item record; v_produto audenia_produtos.produtos%rowtype; v_produtos jsonb;
begin
  if coalesce(length(pg_catalog.btrim(p_nome)),0)<2
     or coalesce(length(pg_catalog.btrim(p_telefone)),0)<6
     or coalesce(length(pg_catalog.btrim(p_endereco)),0)<5
     or pg_catalog.jsonb_typeof(p_itens) is distinct from 'array'
     or pg_catalog.jsonb_array_length(p_itens)<1
     or pg_catalog.jsonb_array_length(p_itens)>30 then
    raise exception 'Dados da encomenda incompletos ou inválidos.';
  end if;
  if coalesce(length(p_horario),0)>80 or coalesce(length(p_pagamento),0)>80 or coalesce(length(p_observacoes),0)>1200 then
    raise exception 'Alguns campos excedem o tamanho permitido.';
  end if;
  for v_item in select x.sku,x.quantidade from pg_catalog.jsonb_to_recordset(p_itens) as x(sku text,quantidade integer) loop
    if coalesce(length(pg_catalog.btrim(v_item.sku)),0)<2 or v_item.quantidade is null or v_item.quantidade<1 or v_item.quantidade>10000 then
      raise exception 'Produto ou quantidade inválida.';
    end if;
    select * into v_produto from audenia_produtos.produtos p where p.sku=pg_catalog.btrim(v_item.sku) and p.ativo=true limit 1;
    if not found then raise exception 'Um dos produtos já não está disponível.'; end if;
    v_subtotal:=v_subtotal+(v_produto.preco*v_item.quantidade);
  end loop;
  if v_subtotal<5000 then raise exception 'O valor mínimo de produtos para entrega ao domicílio é 5.000 Kz.'; end if;
  v_total:=v_subtotal+v_entrega;
  v_codigo:='AUD-'||pg_catalog.upper(pg_catalog.substr(pg_catalog.replace(pg_catalog.gen_random_uuid()::text,'-',''),1,10));
  v_token:=pg_catalog.gen_random_uuid();
  insert into audenia_produtos.encomendas(codigo,nome_cliente,telefone_cliente,endereco_entrega,observacoes,estado,subtotal,custo_entrega,total,token_acompanhamento)
  values(v_codigo,pg_catalog.btrim(p_nome),pg_catalog.btrim(p_telefone),pg_catalog.btrim(p_endereco),
    pg_catalog.concat_ws(E'\\n',nullif(pg_catalog.btrim(p_horario),''),nullif(pg_catalog.btrim(p_pagamento),''),nullif(pg_catalog.btrim(p_observacoes),'')),
    'pendente',v_subtotal,v_entrega,v_total,v_token)
  returning id into v_id;
  for v_item in select x.sku,x.quantidade from pg_catalog.jsonb_to_recordset(p_itens) as x(sku text,quantidade integer) loop
    select * into v_produto from audenia_produtos.produtos p where p.sku=pg_catalog.btrim(v_item.sku) and p.ativo=true limit 1;
    insert into audenia_produtos.itens_encomenda(encomenda_id,produto_id,nome_produto,quantidade,preco_unitario,total_linha)
    values(v_id,v_produto.id,v_produto.nome,v_item.quantidade,v_produto.preco,v_produto.preco*v_item.quantidade);
  end loop;
  select pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object('nome',i.nome_produto,'quantidade',i.quantidade,'precoKg',i.preco_unitario,'subtotal',i.total_linha,'sku',p.sku,'imagemUrl',p.imagem_principal_url))
  into v_produtos from audenia_produtos.itens_encomenda i left join audenia_produtos.produtos p on p.id=i.produto_id
  where i.encomenda_id=v_id;
  return pg_catalog.jsonb_build_object('id',v_id,'codigo',v_codigo,'token',v_token,'subtotal',v_subtotal,'entrega',v_entrega,'total',v_total,'estado','pendente','produtos',coalesce(v_produtos,'[]'::jsonb));
end;
$function$;

create or replace function audenia_produtos.consultar_estado_publico(p_codigo text,p_token uuid)
returns table(codigo text,estado text,atualizado_em timestamptz)
language sql security definer set search_path = ''
as $function$
  select e.codigo,e.estado,e.atualizado_em from audenia_produtos.encomendas e
  where e.codigo=pg_catalog.upper(pg_catalog.btrim(p_codigo))
    and e.token_acompanhamento=p_token limit 1;
$function$;

revoke all on function audenia_produtos.criar_encomenda_publica(text,text,text,text,text,text,jsonb) from public,anon,authenticated;
grant execute on function audenia_produtos.criar_encomenda_publica(text,text,text,text,text,text,jsonb) to anon,authenticated;
revoke all on function audenia_produtos.consultar_estado_publico(text,uuid) from public,anon,authenticated;
grant execute on function audenia_produtos.consultar_estado_publico(text,uuid) to anon,authenticated;
revoke all on table audenia_produtos.encomendas from anon;
revoke all on table audenia_produtos.itens_encomenda from anon;
