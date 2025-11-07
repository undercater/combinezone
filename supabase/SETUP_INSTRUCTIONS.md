# Supabase Database Setup Instructions

Bu dosyalar Supabase veritabanınızı kurmak için hazırlanmıştır.

## Adımlar

### 1. Supabase Dashboard'a Giriş Yapın
- https://supabase.com/dashboard adresine gidin
- Projenize giriş yapın: `mqobjbxwnzlpvmwooprw`

### 2. SQL Editor'ü Açın
- Sol menüden **SQL Editor** seçeneğine tıklayın
- **New Query** butonuna tıklayın

### 3. İlk Migration'ı Çalıştırın
- `migrations/001_initial_schema.sql` dosyasının içeriğini kopyalayın
- SQL Editor'e yapıştırın
- **Run** butonuna tıklayın
- Başarılı mesajını bekleyin

### 4. İkinci Migration'ı Çalıştırın
- `migrations/002_rls_policies.sql` dosyasının içeriğini kopyalayın
- SQL Editor'e yapıştırın
- **Run** butonuna tıklayın
- Başarılı mesajını bekleyin

### 5. Tabloları Kontrol Edin
- Sol menüden **Table Editor** seçeneğine tıklayın
- Şu tabloların oluşturulduğunu kontrol edin:
  - ✅ `users`
  - ✅ `search_jobs`
  - ✅ `search_results`
  - ✅ `quota_log`
  - ✅ `idempotency_log`

### 6. Storage Bucket Oluşturun
- Sol menüden **Storage** seçeneğine tıklayın
- **New bucket** butonuna tıklayın
- Bucket adı: `search-images`
- **Public bucket**: KAPALI (private)
- **File size limit**: 10MB
- **Allowed MIME types**: `image/jpeg`, `image/png`
- **Create bucket** butonuna tıklayın

## Veritabanı Yapısı

### Tablolar
1. **users** - Kullanıcı bilgileri ve kredi durumu
2. **search_jobs** - Arama işleri
3. **search_results** - Arama sonuçları (ürünler)
4. **quota_log** - Kredi işlem geçmişi
5. **idempotency_log** - Tekrar eden istekleri önlemek için

### Stored Procedures
1. **deduct_search_credit** - Kredi düşürme (race condition safe)
2. **add_credits** - Kredi ekleme (IAP için)

## Sonraki Adımlar

1. ✅ Database tabloları oluşturuldu
2. ⏭️ Storage bucket oluşturuldu
3. ⏭️ Google Cloud Vision API yapılandırması
4. ⏭️ Edge Functions oluşturma

## Notlar

- Tüm tablolar RLS (Row Level Security) ile korunmaktadır
- MVP için RLS politikaları gevşek tutulmuştur (Edge Functions kontrol edecek)
- Production'da RLS politikaları sıkılaştırılmalıdır

