# KERTO CARD – Public sales and launch roadmap

This document tracks the work required before accepting real customer payments. A feature is not considered complete until its implementation and a relevant test are recorded.

## Current verified foundation

- [x] Existing card studio retained.
- [x] Supabase production project exists and is healthy in EU Central 2.
- [x] Private subscription schema created: plans, subscriptions, hashed access codes, device activations, payment events and admin users.
- [x] Initial plan records seeded in EUR, USD and CHF. Amounts are provisional and must be approved before they are displayed or charged.
- [x] New billing tables have RLS enabled and are not granted to anon/authenticated.
- [x] Public Drive metadata table no longer grants access to anon.
- [x] Authenticated entitlement RPC created with SECURITY INVOKER, column-level grants and owner-only RLS; Supabase security/performance/health issue scan returned no warnings.
- [x] PWA manifest, app title and description aligned to KERTO CARD.
- [x] Service worker uses same-origin caching and network-first navigation with offline fallback.
- [x] Existing PWA icon files verified as PNG at 192x192 and 512x512.
- [x] Latest verified iOS simulator workflow runs passed for the branding commits.

## Work before public sales

### 1. Product and commercial decisions
- [ ] Confirm final public prices, currencies, taxes and refund/cancellation policy.
- [ ] Confirm whether weekly plan is wanted; review subscription renewal and cancellation terms.
- [ ] Confirm legal seller identity, business address, support email and applicable VAT/tax registrations.
- [ ] Confirm exact products/features included in Free, Pro and any business/team tier.
- [ ] Confirm whether license allows 1, 2 or more active devices and whether transfers are allowed.

### 2. Customer website
- [ ] Build a separate public sales/checkout experience without disrupting the existing studio.
- [ ] Publish legal pages: Terms, Privacy, Refund/Cancellation, Imprint/Company details and support.
- [ ] Verify ownership and DNS/HTTPS for www.kertokart.com before using it as a live destination.
- [ ] Add cookie/privacy controls only where required by actual analytics or marketing tools.
- [ ] Add customer account creation, sign-in, password reset and email verification.

### 3. Payments
- [ ] Select and configure a web payment provider and create real products/prices in its dashboard.
- [ ] Add provider secrets through the Supabase secrets manager; never put secret keys in GitHub or client code.
- [ ] Implement authenticated checkout session creation.
- [ ] Implement signed webhook verification, idempotency and payment reconciliation.
- [ ] Implement refunds, failed payments, cancellations, renewals and customer portal.
- [ ] Do not grant a license based only on a browser redirect; require a verified provider event.
- [ ] For iOS digital subscriptions, implement and validate Apple In-App Purchase / StoreKit where required by App Store rules.

### 4. License and account system
- [x] Deploy authenticated `kerto-entitlement` Edge Function with JWT verification enabled; function returns only the signed-in user's active entitlement.
- [x] Deploy `kerto-redeem-code` with JWT verification and atomic, one-time code redemption; access codes are stored as SHA-256 hashes and redeemed against the signed-in account.
- [x] Deploy `kerto-issue-code` with JWT verification, owner/admin role check, cryptographically random codes and hashed storage; raw code is returned only once.\n- [x] Deploy `kerto-activate-device` with JWT verification, server-side fingerprint hashing and atomic activation-limit enforcement for redeemed access-code subscriptions.
- [x] Enforce access-code activation limits atomically on the server; same-device reactivation is supported.\n- [ ] Add customer-facing device listing and self-service revocation/replacement workflow.
- [ ] Implement subscription entitlement checks on a trusted server.
- [x] Deploy `kerto-activate-device` with JWT verification, server-side SHA-256 device fingerprinting, active-subscription checks and atomic activation-limit enforcement.\n- [ ] Implement customer-facing device listing and self-service revocation/replacement.\n- [ ] Add a plan-level device limit for Stripe/Apple subscriptions (the current activation cap is configured only on redeemed access codes).
- [ ] Implement admin-only tools with audit logs and least-privilege roles.
- [ ] Add rate limits, abuse protection and recovery procedures.
- [ ] Add integration tests for duplicate webhook events, expired plans, refunds and revoked codes.

### 5. Security and operations
- [ ] Resolve the pre-existing RLS-disabled warning on private.user_roles after reviewing its consumers and access model. Do not enable RLS until the role-check dependencies and policies are designed.
- [ ] Audit existing public schema grants and RLS policies.
- [ ] Configure Supabase Auth email templates, allowed redirect URLs and production domain.
- [ ] Configure secrets, backups, monitoring and incident response.
- [ ] Run security review and test with separate customer/admin accounts.

### 6. Release
- [ ] Verify custom domain and public HTTPS.
- [ ] Test checkout end-to-end in provider test mode.
- [ ] Test real device activation on iPhone and web.
- [ ] Test support, cancellation, refund and data deletion flows.
- [ ] Complete App Store real-device, signing, privacy and review requirements.
- [ ] Only then enable live payment mode and announce public sales.

## Open blockers requiring owner input

- Final prices and subscription terms are not approved.
- The domain www.kertokart.com is a visual brand label only; ownership, DNS and production hosting are not verified.
- No payment provider account or credentials are confirmed as connected.
- Seller's legal identity, tax/VAT status and support contact are not confirmed.
- Apple Developer membership and App Store Connect setup are not confirmed.

## Working rule

Continue implementation on the feature branch where choices are reversible and safe. Do not activate live payments, publish unapproved prices, claim legal compliance, expose admin controls, or merge to production until the relevant owner-only prerequisites have been confirmed and tested.
