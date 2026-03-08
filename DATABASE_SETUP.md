# Grace Fellowship CMS - Database Setup Guide

## ⚠️ IMPORTANT: Run These Steps IN ORDER

You're seeing "Database error querying schema" because your database tables haven't been created yet.

---

## Step 1: Access Supabase SQL Editor

1. Go to your Supabase dashboard: https://supabase.com/dashboard
2. Select your project
3. Click **SQL Editor** in the left sidebar (or use the icon)

---

## Step 2: Create Database Tables

1. In the SQL Editor, click **"New Query"**
2. Open the file: `database/schema.sql`
3. **Copy ALL the contents** of `schema.sql`
4. **Paste** into the SQL Editor
5. Click **"Run"** (bottom right corner)
6. ✅ You should see: **"Success. No rows returned"**

This creates:
- `members` table
- `events` table  
- `giving` table
- `attendance` table

---

## Step 3: Create Your Admin Account

1. Open the file: `database/create_admin.sql`
2. **EDIT lines 9-10** with YOUR credentials:
   ```sql
   target_email TEXT := 'your-email@example.com';  -- Change this!
   target_password TEXT := 'YourSecurePassword123!';  -- Change this!
   ```
3. **Copy ALL the contents** after you edit it
4. In Supabase SQL Editor, click **"New Query"**
5. **Paste** the edited SQL
6. Click **"Run"**
7. ✅ You should see: **"Admin user is ready. Email: ..., Password: ..."**

---

## Step 4: (Optional) Add Currency Column Migration

If you already have giving records, run this to add currency support:

1. In SQL Editor, click **"New Query"**
2. Open and copy: `database/currency_migration.sql`
3. Paste and click **"Run"**

---

## Step 5: (Optional) Add Finance Permissions

To enable ownership-based edit controls for finance officers:

1. In SQL Editor, click **"New Query"**
2. Open and copy: `database/finance_permissions_migration.sql`
3. Paste and click **"Run"**

---

## Step 6: Login to Your CMS

1. Open: http://localhost:5173/login.html (or your deployed URL)
2. Select role: **"Admin/Pastor"**
3. Enter the email and password you set in Step 3
4. Click **"Sign In"**

✅ You should now have full access to the admin dashboard!

---

## Troubleshooting

### "relation 'members' does not exist"
- You skipped Step 2. Run `schema.sql` first.

### "Auth user does not exist"
- This is normal before Step 3. Run `create_admin.sql`.

### "Password must be at least 8 characters"
- Edit `create_admin.sql` with a stronger password (at least 8 characters).

### Still getting errors?
- Make sure you're running scripts in a Supabase project (not local PostgreSQL)
- Check that you have `pgcrypto` extension enabled (Supabase has it by default)
- Verify you're logged into the correct Supabase project

---

## Quick Reference: Files to Run (In Order)

1. ✅ `database/schema.sql` - Creates all tables
2. ✅ `database/create_admin.sql` - Creates your admin user (EDIT FIRST!)
3. ⏭️ `database/currency_migration.sql` - Optional, if you have old data
4. ⏭️ `database/finance_permissions_migration.sql` - Optional, for RLS policies

---

**After these steps, your CMS will be fully functional!** 🎉
