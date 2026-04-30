-- =====================================================
-- Schema
-- =====================================================
CREATE SCHEMA IF NOT EXISTS partner;

-- Extension for UUIDs
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- =====================================================
-- 1. Partners (core entity)
-- =====================================================
-- Represents a person or a company
CREATE TABLE partner.partners (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  keycloak_user_id TEXT UNIQUE,

  kind TEXT NOT NULL CHECK (kind IN ('PERSON', 'COMPANY')),

  email TEXT UNIQUE,
  preferred_language TEXT DEFAULT 'de',

  status TEXT DEFAULT 'ACTIVE',

  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- =====================================================
-- 2. Person profile
-- =====================================================
CREATE TABLE partner.person_profiles (
  partner_id UUID PRIMARY KEY
    REFERENCES partner.partners(id) ON DELETE CASCADE,

  first_name TEXT,
  last_name TEXT,
  date_of_birth DATE
);

-- =====================================================
-- 3. Company profile
-- =====================================================
CREATE TABLE partner.company_profiles (
  partner_id UUID PRIMARY KEY
    REFERENCES partner.partners(id) ON DELETE CASCADE,

  company_name TEXT NOT NULL,
  registration_number TEXT,
  vat_number TEXT
);

-- =====================================================
-- 4. Partner roles
-- =====================================================
-- A partner can have multiple roles
CREATE TABLE partner.partner_roles (
  partner_id UUID
    REFERENCES partner.partners(id) ON DELETE CASCADE,

  role TEXT NOT NULL, -- CUSTOMER / EMPLOYEE / AGENT / BROKER

  created_at TIMESTAMPTZ DEFAULT now(),

  PRIMARY KEY (partner_id, role)
);

-- =====================================================
-- 5. Addresses (versioned)
-- =====================================================
-- Stores historical addresses
CREATE TABLE partner.addresses (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  partner_id UUID
    REFERENCES partner.partners(id) ON DELETE CASCADE,

  type TEXT NOT NULL, -- HOME / BILLING / BUSINESS

  street TEXT,
  house_number TEXT,
  postal_code TEXT,
  city TEXT,
  country TEXT,

  valid_from DATE NOT NULL DEFAULT CURRENT_DATE,
  valid_to DATE,

  is_primary BOOLEAN DEFAULT FALSE,

  created_at TIMESTAMPTZ DEFAULT now()
);

-- =====================================================
-- 6. Contact points
-- =====================================================
-- Stores phone numbers, emails, etc.
CREATE TABLE partner.contact_points (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  partner_id UUID
    REFERENCES partner.partners(id) ON DELETE CASCADE,

  type TEXT NOT NULL, -- PHONE / MOBILE / EMAIL
  value TEXT NOT NULL,

  is_primary BOOLEAN DEFAULT FALSE,
  verified_at TIMESTAMPTZ
);

-- =====================================================
-- 7. Bank accounts (versioned)
-- =====================================================
-- Stores payment-relevant bank data
CREATE TABLE partner.bank_accounts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  partner_id UUID
    REFERENCES partner.partners(id) ON DELETE CASCADE,

  iban TEXT NOT NULL,
  bic TEXT,
  bank_name TEXT,
  account_holder TEXT,

  valid_from DATE NOT NULL DEFAULT CURRENT_DATE,
  valid_to DATE,

  is_primary BOOLEAN DEFAULT FALSE,

  created_at TIMESTAMPTZ DEFAULT now()
);

-- =====================================================
-- 8. Partner relationships
-- =====================================================
-- Defines relationships between partners
CREATE TABLE partner.partner_relationships (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  from_partner_id UUID
    REFERENCES partner.partners(id) ON DELETE CASCADE,

  to_partner_id UUID
    REFERENCES partner.partners(id) ON DELETE CASCADE,

  relationship_type TEXT, -- EMPLOYEE_OF / CONTACT_PERSON / MANAGES

  created_at TIMESTAMPTZ DEFAULT now()
);

-- =====================================================
-- 9. Audit log
-- =====================================================
-- Tracks changes for traceability
CREATE TABLE partner.partner_audit_log (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  partner_id UUID
    REFERENCES partner.partners(id) ON DELETE CASCADE,

  changed_at TIMESTAMPTZ DEFAULT now(),
  changed_by TEXT,

  old_data JSONB,
  new_data JSONB
);
