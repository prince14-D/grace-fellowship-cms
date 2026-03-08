-- Create or promote an admin user in Supabase
-- Run this in Supabase SQL Editor.
-- Replace values in the section below before running.

-- 1) Set target user details
DO $$
DECLARE
  target_email TEXT := 'newadmin@gracefellowship.org';
  target_password TEXT := 'ChangeMeNow#2026';
  v_first_name TEXT := 'Pastor';
  v_last_name TEXT := 'Admin';
  v_phone TEXT := '+231880369397';
  v_user_id UUID;
BEGIN
  IF length(target_password) < 8 THEN
    RAISE EXCEPTION 'Password must be at least 8 characters.';
  END IF;

  -- 2) Create auth user if missing, otherwise update existing user
  SELECT id
    INTO v_user_id
  FROM auth.users
  WHERE lower(email) = lower(target_email)
  LIMIT 1;

  IF v_user_id IS NULL THEN
    v_user_id := gen_random_uuid();

    INSERT INTO auth.users (
      id,
      instance_id,
      aud,
      role,
      email,
      encrypted_password,
      email_confirmed_at,
      confirmation_sent_at,
      raw_app_meta_data,
      raw_user_meta_data,
      created_at,
      updated_at
    )
    VALUES (
      v_user_id,
      '00000000-0000-0000-0000-000000000000',
      'authenticated',
      'authenticated',
      target_email,
      crypt(target_password, gen_salt('bf')),
      now(),
      now(),
      jsonb_build_object('provider', 'email', 'providers', array['email']),
      jsonb_build_object('role', 'admin', 'first_name', v_first_name, 'last_name', v_last_name, 'phone', v_phone),
      now(),
      now()
    );
  ELSE
    UPDATE auth.users
    SET
      encrypted_password = crypt(target_password, gen_salt('bf')),
      raw_user_meta_data = COALESCE(raw_user_meta_data, '{}'::jsonb)
        || jsonb_build_object(
          'role', 'admin',
          'first_name', v_first_name,
          'last_name', v_last_name,
          'phone', v_phone
        ),
      updated_at = now(),
      email_confirmed_at = COALESCE(email_confirmed_at, now())
    WHERE id = v_user_id;
  END IF;

  -- 3) Upsert into members table so admin appears in app data
  INSERT INTO public.members (
    first_name,
    last_name,
    phone,
    email,
    status,
    joined_at
  )
  VALUES (
    v_first_name,
    v_last_name,
    v_phone,
    target_email,
    'active',
    CURRENT_DATE
  )
  ON CONFLICT (email)
  DO UPDATE SET
    first_name = EXCLUDED.first_name,
    last_name = EXCLUDED.last_name,
    phone = EXCLUDED.phone,
    status = 'active';

  RAISE NOTICE 'Admin user is ready. Email: %, Password: %', target_email, target_password;
END $$;
