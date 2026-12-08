-- Run once in a new Supabase project.
create table public.customers(id uuid primary key default gen_random_uuid(), owner uuid not null default auth.uid() references auth.users, name text not null, phone text default '', address text default '');
create table public.products(id uuid primary key default gen_random_uuid(), owner uuid not null default auth.uid() references auth.users, name text not null, price numeric(14,2) not null check(price>=0));
create table public.documents(id bigint generated always as identity primary key, owner uuid not null default auth.uid() references auth.users, kind text not null check(kind in ('Invoice','Quotation')), customer jsonb not null, items jsonb not null, issued date not null default current_date, due date, discount numeric(14,2) not null default 0 check(discount>=0), total numeric(14,2) not null check(total>=0), notes text default '', source_quote bigint unique references public.documents(id));
create table public.payments(id uuid primary key default gen_random_uuid(), owner uuid not null default auth.uid() references auth.users, document_id bigint not null references public.documents(id), amount numeric(14,2) not null check(amount>0), paid_on date not null default current_date, reference text default '');
create table public.settings(owner uuid primary key default auth.uid() references auth.users, profile jsonb not null);
do $$ declare t text; begin foreach t in array array['customers','products','documents','payments','settings'] loop execute format('alter table public.%I enable row level security',t); execute format('create policy own_rows on public.%I for all to authenticated using (owner=auth.uid()) with check (owner=auth.uid())',t); end loop; end $$;
revoke all on public.documents,public.payments from anon,authenticated;
grant select on public.documents,public.payments to authenticated;
create function public.create_document(k text,c jsonb,it jsonb,d date,du date,disc numeric,n text,q bigint default null) returns bigint language plpgsql security definer set search_path='' as $$ declare s numeric; result bigint; begin
if auth.uid() is null then raise exception 'Login required'; end if;
if k not in ('Invoice','Quotation') or coalesce(trim(c->>'name'),'')='' or jsonb_typeof(it) <> 'array' or jsonb_array_length(it)=0 then raise exception 'Invalid document'; end if;
if exists(select 1 from jsonb_array_elements(it) x where coalesce(trim(x->>'description'),'')='' or coalesce((x->>'qty')::numeric,0)<=0 or coalesce((x->>'price')::numeric,-1)<0) then raise exception 'Invalid item'; end if;
select round(sum((x->>'qty')::numeric*(x->>'price')::numeric),2) into s from jsonb_array_elements(it) x;
if disc is null or disc<0 or disc>s then raise exception 'Invalid discount'; end if;
if q is not null and (k<>'Invoice' or not exists(select 1 from public.documents where id=q and owner=auth.uid() and kind='Quotation')) then raise exception 'Invalid quotation'; end if;
insert into public.documents(owner,kind,customer,items,issued,due,discount,total,notes,source_quote) values(auth.uid(),k,c,it,d,du,disc,s-disc,n,q) returning id into result; return result; end $$;
create function public.record_payment(doc bigint,amt numeric,dt date,ref text) returns void language plpgsql security definer set search_path='' as $$ declare t numeric; p numeric; begin
select total into t from public.documents where id=doc and owner=auth.uid() and kind='Invoice' for update;
if not found then raise exception 'Invoice not found'; end if;
select coalesce(sum(amount),0) into p from public.payments where document_id=doc;
if amt is null or amt<=0 or round(amt,2)>t-p then raise exception 'Invalid payment amount'; end if;
insert into public.payments(owner,document_id,amount,paid_on,reference) values(auth.uid(),doc,amt,dt,ref); end $$;
revoke all on function public.create_document(text,jsonb,jsonb,date,date,numeric,text,bigint),public.record_payment(bigint,numeric,date,text) from public;
grant execute on function public.create_document(text,jsonb,jsonb,date,date,numeric,text,bigint),public.record_payment(bigint,numeric,date,text) to authenticated;
