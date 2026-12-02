# Yaver: Son Durum ve Yol Haritası

Tarih: 2 Aralık 2026. Kapsam: backend (Ktor) + Flutter. Android bırakıldı.

Bu döküman bir öneri. Kod yazmadan önce birlikte üzerinden geçip en sondaki soruları netleştireceğiz.

---

## 1. Son durum

### Backend (`yaver-backend`)
| | |
|---|---|
| Teknoloji | Kotlin 2.4.20, Ktor 3.6.1, Exposed 1.3.0, PostgreSQL 17 (Docker), JWT (24 saat), BCrypt |
| Endpoint'ler | `POST /auth/register`, `POST /auth/login`, `GET /auth/me`, `GET/POST /tasks`, `PATCH/DELETE /tasks/{id}` |
| Veri | `users (id, email, passwordHash)`, `tasks (id, user_id, title, done)` |
| Git | 2 commit (son değişiklik 10 Kasım). Commit edilmemiş tek değişiklik `docker-compose.yml` |
| Test | Sadece `GET /` testi var, o da çalışan bir veritabanı istiyor |

### Flutter (`yaver-flutter`)
- 14 Kasım'dan beri değişmedi. Backend'in sunduğu her şeyi kullanıyor:
  - Giriş ve kayıt
  - Oturum yönetimi ve 401'de otomatik çıkış
  - Görev ekleme, düzenleme, tamamlama, silme
  - Profil ekranında dil seçimi ve çıkış
- `flutter analyze` temiz, 8 test geçiyor.
- Henüz git deposu değil.

---

## 2. Backend'de önce düzeltilmesi gerekenler

Yeni özellikten önce yapılacak küçük temizlikler. Çoğu birkaç satır.

| # | Sorun | Neden önemli | Çözüm |
|---|---|---|---|
| 1 | `docker-compose.yml`: `$DB_PASSWORD:yaver_dev_password`. Commit'li hali `${DB_PASSWORD:yaver_dev_password}` de hatalı | Yeni bir makinede veya volume silinince compose çalışmaz | `${DB_PASSWORD:-yaver_dev_password}` |
| 2 | `Routing.kt`'nin sonunda kimlik doğrulamasız eski `GET/POST /tasks` route'ları ve `/hello/{name}` var | Şu an 401 döndüğü için zararsız, ama kafa karıştırıyor ve yanlışlıkla aktif olabilir | Silmek |
| 3 | Hata yakalama (`StatusPages`) yok | Bozuk JSON, eksik alan veya beklenmeyen bir hata `{"error": ...}` formatında dönmüyor; Flutter bu durumda sadece genel bir hata mesajı gösterebiliyor | `StatusPages` ile tüm hataları `ErrorResponse`'a çevirmek |
| 4 | Başlık doğrulaması eksik: 255 karakterden uzun başlık veritabanı hatası verip 500 dönüyor. `PATCH` başlığı trim etmiyor, boş başlığı kabul ediyor | Kullanıcı anlamsız bir hata görüyor | Ortak bir doğrulama fonksiyonu |
| 5 | `POST /tasks` 201 yerine 200 dönüyor | REST kuralı (Flutter ikisini de kabul ediyor) | 201 |
| 6 | **Migration yok**: `SchemaUtils.create` var olan tabloya yeni kolon eklemez | Görevlere yeni alan eklediğimiz anda gerekli. Yoksa her seferinde geliştirme veritabanını silmek zorunda kalırız | **Flyway**: `db/migration/V1__init.sql`, `V2__...` |
| 7 | `Routing.kt` hem HTTP'yi hem veritabanı işini yapıyor | Yapay zekâ asistanı da görev ekleyip silecek. Aynı mantık iki yerde olmasın | `TaskRepository` katmanı. Route'lar da asistan araçları da bunu çağırır. Dosyalar `auth/`, `tasks/` diye ayrılır |
| 8 | `Accept-Language` başlığına bakılmıyor | Uygulama İngilizceyken hata mesajları Türkçe geliyor | Küçük bir mesaj sözlüğü (tr/en) |
| 9 | Testler gerçek veritabanına bağlı | Değişiklikleri güvenle yapabilmek için test gerekiyor | Testcontainers (Docker'da geçici Postgres) ile auth ve görev testleri |
| 10 | README'de Android istemcisinden bahsediliyor | Güncel değil | README'yi Flutter'a göre güncellemek |

Bu maddelerin hiçbiri büyük bir mimari değişiklik değil. Ktor + Exposed + Postgres yapısı bu proje için yeterli.

---

## 3. Yeni özellik önerileri

### Faz 1: Görevleri zenginleştirmek
Şu an bir görevde sadece başlık ve tamamlandı bilgisi var. Asistanın işe yaraması için de birkaç alan daha gerekiyor ("yarına toplantı notu ekle" gibi istekler için).

| Alan | Tip | Not |
|---|---|---|
| `createdAt`, `updatedAt` | timestamp | Sunucu doldurur. Sıralama için id yerine bunu kullanırız |
| `dueDate` | tarih (opsiyonel) | Son tarih. Flutter'da tarih seçici |
| `priority` | `LOW / NORMAL / HIGH` | Varsayılan `NORMAL` |
| `note` | metin (opsiyonel) | Kısa açıklama |

Flutter tarafında:
- Görev formu bottom sheet'ten tam ekrana veya daha büyük bir sheet'e geçer.
- Listede son tarih ve öncelik rozeti gösterilir.
- "Bugün / Gecikmiş / Sonra" diye gruplama yapılabilir.

Backend tarafında:
- `GET /tasks?done=false` gibi basit bir filtre.
- Sayfalama şimdilik gerekmiyor: kullanıcı başına görev sayısı küçük, eklemek erken olur.

### Faz 2: Yapay zekâ asistanı (projenin asıl hedefi)
README'deki hedef: doğal dille yazılanı görev işlemlerine çevirmek. Örneğin "Yarın için market alışverişi ekle, dünkü raporu da tamamlandı yap."

**Akış**
```
Flutter (sohbet ekranı)
  └─ POST /assistant/chat  { message, conversationId? }   (JWT ile)
       Backend
        ├─ Claude API'ye mesaj ve araç tanımları gönderilir
        ├─ Claude araç çağırır: list_tasks / create_task / update_task / delete_task
        ├─ Backend aracı TaskRepository ile JWT'deki kullanıcı adına çalıştırır
        ├─ Sonuç Claude'a geri verilir. Claude bitirene kadar döngü sürer
        └─ Cevap: { reply, changedTasks }
  └─ Flutter cevabı gösterir, görev listesini yeniler
```

**Teknik seçimler (önerim)**

| Konu | Öneri | Gerekçe |
|---|---|---|
| Model | `claude-opus-5-5` (giriş $4, çıkış $20, 1 milyon token başına) | Anthropic'in varsayılan önerisi |
| Effort | `low` | Sohbet ve basit araç çağrıları için yeterli; Opus 5.5'te varsayılan `medium` olduğu için açıkça yazacağız |
| SDK | `com.anthropic:anthropic-java` | Resmî Java SDK'sı Kotlin'den doğrudan kullanılıyor |
| Döngü | Messages API + kendi araç döngümüz, Ktor içinde | Araçlar zaten backend'in kendi veritabanında çalışıyor. 4 küçük araç var, sandbox gerekmiyor, beta özelliğe bağımlı kalmıyoruz |
| Alternatif | **Managed Agents** (Anthropic'in barındırdığı ajan) | Döngüyü ve çalışma ortamını Anthropic çalıştırır. Ama beta, token ücretine ek olarak oturum süresi de ücretlendirilir ve sohbet geçmişi Anthropic'te tutulur. Bizim basit senaryomuz için gereksiz bulduğum için önermiyorum; istersen bu yolu da seçebiliriz |
| Araç güvenliği | Araçların hiçbir parametresi `userId` almaz. Kullanıcı her zaman JWT'den gelir | Model başka bir kullanıcının görevine erişemez |
| Araç şeması | `strict: true` | Claude'un gönderdiği parametreler şemaya her zaman uyar |
| Silme | Önerim: asistan silmeden önce Flutter'da onay istesin | Yanlış anlaşılan bir cümle görevleri silmesin |
| API anahtarı | Sadece backend'de `ANTHROPIC_API_KEY` ortam değişkeni | Anahtar asla Flutter uygulamasına girmez |
| Maliyet kontrolü | Kullanıcı başına günlük mesaj limiti, prompt caching | Kabaca mesaj başına birkaç cent (sistem promptu, araçlar ve 1–2 araç turu). Caching bunu belirgin şekilde düşürür. Kesin rakamı ilk denemelerde ölçeriz |
| Reddetme durumu | `fallbacks: "default"` (beta) | Model nadiren bir isteği güvenlik sebebiyle reddederse otomatik olarak yedek modele geçer |

**Sohbet geçmişi**
- Önerim: veritabanında `conversations` ve `messages` tabloları.
- Claude'a giden içerik olduğu gibi (JSON) saklanır ve her istekte geri gönderilir. API bu içeriğin değiştirilmeden gönderilmesini bekliyor; bunu en güvenli şekilde sunucuda tutarak sağlarız.
- Böylece Flutter'da da geçmiş sohbet ekranı olur.

**Streaming**
- İlk sürümde cevap tek parça gelsin, Flutter'da "yazıyor…" göstergesi olsun.
- İkinci adımda SSE ile kelime kelime akış eklenebilir. Kullanıcı deneyimi açısından güzel ama ilk sürüme gerek yok.

### Faz 3: Sonra düşünülecekler
- **Hesap silme:** Uygulamada hesap oluşturma varsa App Store hesap silmeyi de zorunlu tutuyor. Yayınlamadan önce gerekli: `DELETE /auth/me`, görevler de silinir.
- **Şifre değiştirme.**
- **Refresh token:** Token 24 saat geçerli, kullanıcı her gün yeniden giriş yapmak zorunda kalıyor.
- **Hatırlatıcı ve bildirim:** Önce yerel bildirim (`flutter_local_notifications`, `dueDate`'e göre) yeterli. Sunucudan bildirim (FCM) için Firebase projesi gerekir.
- **Deploy:** Backend için bir sunucu (Railway, Fly.io, kendi VPS'in) ve HTTPS.

---

## 4. Önerilen sıra

1. **Hazırlık:**
   - Flutter'a `git init`.
   - Backend temizliği: madde 1–5, 7 ve 10.
   - Flyway (madde 6).
   - StatusPages.
   - Testler (madde 9).
2. **Faz 1:** Önce backend'e görev alanları ve migration, sonra Flutter'da model, form ve liste. Simülatörde test.
3. **Faz 2:** Önce backend'e `TaskRepository`, Claude istemcisi, araçlar ve `/assistant/chat`, curl ile test. Sonra Flutter'da sohbet ekranı ve görev listesinin yenilenmesi. Simülatörde test.
4. **Faz 2b:** Streaming ve dil desteği (madde 8).
5. **Faz 3:** İhtiyaca göre.

Her adımın sonunda neyi neden yaptığımı kısaca özetleyeceğim.

---

## 5. Senin kararın gereken sorular

1. **Görev alanları:** `dueDate`, `priority`, `note` yeterli mi? Kategori veya etiket ister misin?
2. **Model:** Opus 5.5 ile mi başlayalım, yoksa daha ucuz bir model mi istersin? Sonnet 5.5 giriş $2 / çıkış $10, Haiku 5.5 giriş $0.10 / çıkış $0.50 (1 milyon token başına).
3. **Döngü:** Kendi döngümüz (Messages API) mı, Managed Agents mı?
4. **Sohbet geçmişi** veritabanında saklansın mı?
5. **Silme onayı:** Asistan bir görevi silmeden önce kullanıcıdan onay istesin mi?
6. **Claude API anahtarın** var mı? Yoksa console.anthropic.com'dan almak gerekecek. Anahtarı ben görmeyeceğim, sen ortam değişkeni olarak gireceksin.
7. **Git:** Backend değişikliklerini `main`'e mi commit edeyim, ayrı bir dalda mı çalışayım? Flutter için GitHub'da depo açacak mısın?
