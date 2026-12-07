create or replace function public.kerto_activate_device(
  p_user_id uuid,
  p_device_fingerprint_hash text,
  p_device_label text,
  p_platform text
) returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_subscription_id uuid;
  v_period_end timestamptz;
  v_limit integer;
  v_active_count integer;
  v_device_id uuid;
begin
  if p_user_id is null
     or p_device_fingerprint_hash is null
     or p_device_fingerprint_hash !~ '^[0-9a-f]{64}$'
     or p_platform not in ('web','ios','other') then
    return jsonb_build_object('ok', false, 'code', 'invalid_request');
  end if;

  select s.id, s.current_period_end
    into v_subscription_id, v_period_end
  from private.subscriptions s
  where s.user_id = p_user_id
    and s.status = 'active'
    and (s.current_period_end is null or s.current_period_end > pg_catalog.now())
  order by s.current_period_end desc nulls first, s.created_at desc
  limit 1
  for update;

  if v_subscription_id is null then
    return jsonb_build_object('ok', false, 'code', 'active_subscription_required');
  end if;

  select ac.max_activations into v_limit
  from private.access_codes ac
  where ac.subscription_id = v_subscription_id
    and ac.status = 'redeemed'
    and ac.redeemed_by = p_user_id
  order by ac.redeemed_at desc nulls last
  limit 1;

  if v_limit is null then
    return jsonb_build_object('ok', false, 'code', 'activation_limit_unconfigured');
  end if;

  select da.id into v_device_id
  from private.device_activations da
  where da.user_id = p_user_id
    and da.device_fingerprint_hash = p_device_fingerprint_hash
  for update;

  if v_device_id is not null then
    update private.device_activations
       set subscription_id = v_subscription_id,
           device_label = nullif(pg_catalog.left(pg_catalog.trim(coalesce(p_device_label, '')), 80), ''),
           platform = p_platform,
           last_seen_at = pg_catalog.now(),
           revoked_at = null
     where id = v_device_id;
    return jsonb_build_object('ok', true, 'code', 'already_activated', 'device_id', v_device_id, 'activation_limit', v_limit);
  end if;

  select pg_catalog.count(*)::integer into v_active_count
  from private.device_activations da
  where da.user_id = p_user_id
    and da.subscription_id = v_subscription_id
    and da.revoked_at is null;

  if v_active_count >= v_limit then
    return jsonb_build_object('ok', false, 'code', 'device_limit_reached', 'activation_limit', v_limit, 'active_devices', v_active_count);
  end if;

  insert into private.device_activations (
    user_id, subscription_id, device_fingerprint_hash, device_label, platform,
    activated_at, last_seen_at, revoked_at
  ) values (
    p_user_id, v_subscription_id, p_device_fingerprint_hash,
    nullif(pg_catalog.left(pg_catalog.trim(coalesce(p_device_label, '')), 80), ''),
    p_platform, pg_catalog.now(), pg_catalog.now(), null
  ) returning id into v_device_id;

  return jsonb_build_object('ok', true, 'code', 'activated', 'device_id', v_device_id, 'activation_limit', v_limit, 'active_devices', v_active_count + 1);
end;
$$;
revoke all on function public.kerto_activate_device(uuid,text,text,text) from public, anon, authenticated;
grant execute on function public.kerto_activate_device(uuid,text,text,text) to service_role;
create index if not exists device_activations_subscription_active_idx on private.device_activations (subscription_id, revoked_at);
