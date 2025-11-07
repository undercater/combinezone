# Combinezone - Security Guide

## API Key Management

### Never Commit Keys
```bash
# .gitignore
.env
*.env
secrets/
Config.local.swift
```

### Use Environment Variables
- iOS: Use Xcode build configurations
- Backend: Use Supabase secrets
- Never hardcode keys in source code

## Authentication & Authorization

### DeviceCheck Integration
- Verify device authenticity with Apple
- Prevent bot/fake device access
- Required for guest users

### Apple Sign In
- Use Apple's authentication
- Store `apple_sub` (subject identifier)
- Merge guest accounts on sign-in

### Row-Level Security (RLS)
All database tables have RLS enabled:
- Users can only access their own data
- Search jobs are user-scoped
- Results are linked to user's jobs

## Data Protection

### Image Storage
- Store images in Supabase Storage (private bucket)
- Use signed URLs for temporary access
- Delete images after 30 days (automated)

### User Data
- Hash device IDs before logging
- Don't store full images in database
- Encrypt sensitive data at rest (Supabase default)

### API Requests
- Use HTTPS only (enforced)
- Validate all inputs server-side
- Sanitize user inputs before database queries

## Credit System Security

### Atomic Operations
- Use database transactions for credit deduction
- Prevent race conditions with row locks
- Idempotency keys prevent double-charging

### IAP Verification
- Verify all purchases server-side with Apple
- Check for duplicate transactions
- Store transaction IDs to prevent replay attacks

## Edge Function Security

### Input Validation
```typescript
// Validate image size
if (imageSize > 10 * 1024 * 1024) { // 10MB max
  return new Response({ error: 'image_too_large' }, { status: 400 })
}

// Validate category
const validCategories = ['sneaker', 'bag', 'clothing']
if (!validCategories.includes(category)) {
  return new Response({ error: 'invalid_category' }, { status: 400 })
}
```

### Rate Limiting
- Guest users: 10 searches/hour
- Premium users: 100 searches/hour
- Track in Redis or database

### Error Handling
- Don't expose internal errors to clients
- Log errors server-side only
- Return generic error messages

## iOS App Security

### Keychain Storage
```swift
// Store sensitive data in Keychain
let keychain = Keychain(service: "com.combinezone")
keychain["user_id"] = userId
```

### Certificate Pinning (Optional)
- Pin Supabase SSL certificate
- Prevent MITM attacks
- Use for production only

### Code Obfuscation
- Enable Swift compiler optimizations
- Don't include debug symbols in release builds
- Use ProGuard/R8 for sensitive code (if using React Native)

## Database Security

### SQL Injection Prevention
- Use parameterized queries (Supabase default)
- Never concatenate user input into SQL
- Use stored procedures for complex operations

### Backup Strategy
- Daily automated backups (Supabase)
- Test restore procedures quarterly
- Store backups encrypted

## Compliance

### GDPR
- Allow users to delete their data
- Provide data export functionality
- Clear privacy policy

### App Store Guidelines
- Transparent credit pricing
- Clear refund policy
- No misleading claims

## Security Checklist

### Pre-Launch
- [ ] All API keys secured (not in code)
- [ ] RLS policies tested
- [ ] Input validation implemented
- [ ] Error messages don't leak info
- [ ] HTTPS enforced everywhere
- [ ] IAP verification working
- [ ] Rate limiting active

### Post-Launch
- [ ] Monitor for suspicious activity
- [ ] Review error logs weekly
- [ ] Rotate API keys quarterly
- [ ] Update dependencies monthly
- [ ] Security audit annually

## Incident Response

### If API Key Leaked
1. Rotate key immediately
2. Review access logs
3. Notify affected users (if needed)
4. Update documentation

### If Data Breach Suspected
1. Isolate affected systems
2. Review access logs
3. Notify users within 72 hours (GDPR)
4. Document incident

## Best Practices

1. **Principle of Least Privilege**: Only grant necessary permissions
2. **Defense in Depth**: Multiple security layers
3. **Regular Updates**: Keep dependencies updated
4. **Security Monitoring**: Track anomalies
5. **User Education**: Clear privacy policy

