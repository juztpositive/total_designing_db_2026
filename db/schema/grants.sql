do $$
begin
    if not exists (select 1 from pg_roles where rolname = 'inspector') then
        create role inspector login password 'NetoSQL2025';
    else
        alter role inspector with login password 'NetoSQL2025';
    end if;
end
$$;

grant usage on schema saltykov_food to inspector;
grant all privileges on all tables in schema saltykov_food to inspector;
grant all privileges on all sequences in schema saltykov_food to inspector;
grant execute on all functions in schema saltykov_food to inspector;
grant execute on all procedures in schema saltykov_food to inspector;
grant usage on schema exts to inspector;
grant execute on all functions in schema exts to inspector;