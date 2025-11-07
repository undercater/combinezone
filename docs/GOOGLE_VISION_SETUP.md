# Google Cloud Vision API Setup Guide

Bu rehber Google Cloud Vision API'yi Combinezone projesine bağlamak için adım adım talimatlar içerir.

## Adım 1: Google Cloud Console'a Giriş

1. [Google Cloud Console](https://console.cloud.google.com) adresine gidin
2. Google hesabınızla giriş yapın
3. Eğer ilk kez kullanıyorsanız, ücretsiz deneme hesabı oluşturun ($300 kredi)

## Adım 2: Proje Oluşturma

1. Üst menüden **Proje Seç** (veya **Select a project**) tıklayın
2. **YENİ PROJE** (veya **NEW PROJECT**) butonuna tıklayın
3. Proje adı: `combinezone` (veya istediğiniz bir isim)
4. **Oluştur** (veya **Create**) butonuna tıklayın
5. Proje oluşturulduktan sonra, üst menüden yeni projeyi seçin

## Adım 3: Cloud Vision API'yi Etkinleştirme

1. Sol menüden **API'ler ve Hizmetler** (veya **APIs & Services**) → **Kütüphane** (veya **Library**) seçin
2. Arama kutusuna **"Cloud Vision API"** yazın
3. **Cloud Vision API** sonucuna tıklayın
4. **ETKİNLEŞTİR** (veya **ENABLE**) butonuna tıklayın
5. Birkaç saniye bekleyin, API etkinleştirilecek

## Adım 4: API Anahtarı Oluşturma

1. Sol menüden **API'ler ve Hizmetler** (veya **APIs & Services**) → **Kimlik Bilgileri** (veya **Credentials**) seçin
2. Üstteki **+ KİMLİK BİLGİSİ OLUŞTUR** (veya **+ CREATE CREDENTIALS**) butonuna tıklayın
3. **API anahtarı** (veya **API key**) seçeneğini seçin
4. API anahtarı oluşturulacak ve bir popup'ta gösterilecek
5. **Kopyala** (veya **Copy**) butonuna tıklayarak anahtarı kopyalayın
6. **Kapat** (veya **Close**) butonuna tıklayın

⚠️ **ÖNEMLİ:** API anahtarını güvenli bir yere kaydedin, tekrar gösterilmeyecek!

## Adım 5: API Anahtarını Kısıtlama (Güvenlik)

1. **Kimlik Bilgileri** (veya **Credentials**) sayfasında, oluşturduğunuz API anahtarına tıklayın
2. **API kısıtlamaları** (veya **API restrictions**) bölümünde:
   - **Anahtarı kısıtla** (veya **Restrict key**) seçeneğini işaretleyin
   - **API'leri seç** (veya **Select APIs**) seçeneğini seçin
   - **Cloud Vision API**'yi işaretleyin
   - **Kaydet** (veya **Save**) butonuna tıklayın

3. **Uygulama kısıtlamaları** (veya **Application restrictions**) bölümünde:
   - MVP için şimdilik **Hiçbiri** (veya **None**) bırakabilirsiniz
   - Production'da IP adresi veya HTTP referrer kısıtlaması ekleyebilirsiniz

## Adım 6: Proje Bilgilerini Not Etme

Aşağıdaki bilgileri not edin:

- **Project ID**: Üst menüde proje adının yanında gösterilir (örn: `combinezone-123456`)
- **API Key**: Adım 4'te kopyaladığınız anahtar
- **Endpoint**: `https://vision.googleapis.com/v1/images:annotate`

## Adım 7: API'yi Test Etme

Terminal'de aşağıdaki komutu çalıştırarak API'nin çalıştığını test edin:

```bash
# Küçük bir test görüntüsü için base64 encoded string kullanın
# Örnek: Beyaz bir kare görüntüsü
curl -X POST "https://vision.googleapis.com/v1/images:annotate?key=YOUR_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "requests": [{
      "image": {
        "content": "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg=="
      },
      "features": [{
        "type": "WEB_DETECTION",
        "maxResults": 10
      }]
    }]
  }'
```

Başarılı bir yanıt alırsanız, API çalışıyor demektir!

## Adım 8: Supabase'e Environment Variables Ekleme

1. [Supabase Dashboard](https://supabase.com/dashboard) → Projenize gidin
2. Sol menüden **Project Settings** → **Edge Functions** seçin
3. **Secrets** sekmesine gidin
4. Aşağıdaki secret'ları ekleyin:

```
GOOGLE_CLOUD_VISION_PROJECT_ID = combinezone-123456 (sizin project ID'niz)
GOOGLE_CLOUD_VISION_API_KEY = AIza... (sizin API key'iniz)
GOOGLE_CLOUD_VISION_ENDPOINT = https://vision.googleapis.com/v1/images:annotate
```

5. Her secret için **Add secret** butonuna tıklayın ve değeri girin
6. **Save** butonuna tıklayın

## Sorun Giderme

### API anahtarı çalışmıyor
- API anahtarının doğru kopyalandığından emin olun
- Cloud Vision API'nin etkinleştirildiğini kontrol edin
- API kısıtlamalarını kontrol edin

### Quota hatası alıyorum
- Google Cloud Console → **API'ler ve Hizmetler** → **Kotalar** (Quotas) bölümünden kullanımınızı kontrol edin
- Ücretsiz tier'da günlük limitler var

### Faturalama endişesi
- Google Cloud ücretsiz tier'da aylık 1,000 istek ücretsiz
- Faturalandırmayı kontrol etmek için: **Faturalandırma** (Billing) → **Bütçeler ve uyarılar** (Budgets & alerts)

## Sonraki Adımlar

API bağlandıktan sonra:
1. ✅ Edge Functions'da Vision API entegrasyonu yapılacak
2. ✅ Test görüntüleri ile API test edilecek
3. ✅ Production'da rate limiting ve error handling eklenecek

---

**Not:** API anahtarınızı asla public repository'lere commit etmeyin! Sadece Supabase secrets'ta saklayın.

