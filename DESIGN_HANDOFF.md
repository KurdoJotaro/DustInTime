# Dust in Time — Tasarım, Kurulum ve Ortak Devir Panosu

> **Ajan Çalışma Kuralı (UE 5.6 Güvenlik Protokolü — ZORUNLU):**
> * UE 5.6 için MCP köprüsü kullanılmayacaktır. **Python/MCP ile `.uasset`, `.umap` veya Blueprint enjeksiyonu/oluşturması KESİNLİKLE YASAKTIR** (motor çökmesi riski).
> * Ajanın görevi; Unreal Editor UI üzerinden adım adım rehberlik etmek, Blueprint node/mimari tasarımı sunmak, dosya çakışmalarını önlemek, Git iş akışını desteklemek ve **bu dosyayı her push öncesi güncel tutmaktır**.
> * **Ortak İletişim:** Abdii, Rojo ve her iki tarafın ajanları birbirleriyle bu dokümandaki **Canlı Durum ve Devir Panosu** üzerinden haberleşir.

## 0. Canlı Durum ve Devir Panosu (Abdii ↔ Rojo Relay)

* **Mevcut Faz:** **Faz 1 Tamamlandı** (`https://github.com/KurdoJotaro/DustInTime`) → **Faz 2 (3 Geniş Alan Zemin & Dikey Dilim)** başlıyor.
* **Şu Anki Sıra:** **Abdii** (`abdii` branch'inde `L_MainPersistent` içinde 3 geniş alan kurulumunu ve asset `Migrate` işlemini yapıyor).
* **Git Akışı (Branch + PR):** Doğrudan `main`'e push yapılmaz. **Abdii** (`abdii` / `abdii/<görev>`) ve **Rojo** (`rojo` / `rojo/<görev>`) kendi branch'lerinde çalışır, pushlar ve GitHub üzerinden `main`'e **Pull Request (PR)** açar.

### Dosya / Klasör Sahipliği Kilidi (Zero-Conflict Contract)

| Alan / Klasör | Sahibi | Not |
| :--- | :--- | :--- |
| `Layers/*/Art/`, `Layers/*/Sequences/`, `Audio/` | **Abdii** | Görsel ortam, ışık, SkySphere/PostProcess, ses ve Sequencer sahnelemeleri |
| `Core/`, `Systems/`, `UI/`, `Layers/*/Gameplay/` | **Rojo** | Timer, katman geçişi, monitör sistemi, etkileşim, Zaman Makinesi (`BP_TimeMachine`), HUD |
| `Maps/L_MainPersistent`, `Config/*.ini`, `DustInTime.uproject` | **Ortak** | Sırayla (turn-based PR) düzenlenir; sahne içi düzen Outliner klasörleriyle sağlanır |

### Katman Koordinat ve İsimlendirme Sözleşmesi (Abdii ↔ Rojo Arayüzü)

* **Tek Ana Harita:** `L_MainPersistent` *(Sublevel yok; 3 geniş katman tek harita içinde **1 km (`100.000` birim)** aralıkla ve World Outliner klasörlerinde — `Layer1_Real`, `Layer2_Mid`, `Layer3_Deep` — tutulur).*
* **Katman Koordinatları, Spawn Etiketleri & Ortam Paketleri:**
  * **Katman 1 (Gerçek Dünya — Bilimsel Tesis):** `(0, 0, 0)` · Spawn etiketi: `Spawn_L1` · **`Sci-Fi Bio Laboratory`** *(291k vert'lik 3 ağaç hariç, dokular 1K)* + **`LED_Generator`** *(yalnızca `M_Led`/`MI_Led`)* + `Realistic Lab`'den 3–5 cihaz.
  * **Katman 2 (Orta Katman — Stilize Yankı):** `(0, 100000, 0)` · Spawn etiketi: `Spawn_L2` · **`Modular Low Poly Factory [Desktop & Mobile]`** *(69 mesh, 2 materyal, 2× 1K doku)* + **`AdvancedPortalsSystemVFX`**.
  * **Katman 3 (En Derin Katman — Soyut Çatlak):** `(0, 200000, 0)` · Spawn etiketi: `Spawn_L3` · **`SciFi Dark Fantasy — 'The Orb'`** *(39 mesh + Orb + Niagara FX)* + **`AdvancedPortalsSystemVFX`**.

### Abdii'nin Aktif Görevleri (Şimdi)

1. ~~`Content/_Game/` klasör iskeletini ve tek ana harita `L_MainPersistent`'ı (`Empty Level`) oluşturmak + `Maps & Modes` varsayılanı yapmak + `abdii` branch'ine geçmek.~~ **(Tamamlandı ✅)**
2. Geçici boş `AssetStaging` UE 5.6 projesinden yalnızca seçilen hafif mesh/materyal/VFX'leri `Migrate` ederek `Content/_Game/Layers/` altına almak (büyük paketleri asla doğrudan `DustInTime`'a eklememek).
3. `L_MainPersistent` içinde `(0,0,0)`, `(0,100000,0)`, `(0,200000,0)` merkezlerine 3 geniş alanı (`Layer1_Real`, `Layer2_Mid`, `Layer3_Deep` Outliner klasörleri), kendi `SkySphere` + `Unbound=False` `PostProcessVolume` + `PlayerStart` (`Spawn_L1`, `Spawn_L2`, `Spawn_L3`), gökyüzü/`The Orb` yüzeyi çatlak penceresi konumu, Erken Çıkış portalı ve Zaman Makinesi yer tutucularını yerleştirmek.

### Rojo Geldiğinde Hazır Görev Kuyruğu (Rojo'nun Ajanı İçin Başlangıç Listesi)

1. `GI_LoopState` (`bHasDiedOnce`) ve `GM_TimeLoop` (`MasterTimer`, 20/60/120 sn varsayılan çarpanlar `1x/3x/6x`, `3 → 2 → 1` otomatik katman geçişi + erken çıkış kalan süre aktarımı).
2. `BPI_Interactable` + `BP_PlayerFPS` (`E` tuşu ile LineTrace etkileşim).
3. `BP_SkyRift` (Gökyüzünde / `The Orb` yüzeyinde dev çatlak penceresi: `SceneCapture2D` 512×512 + `AdvancedPortalsSystemVFX` halkası + yalnızca aktif katmanın üst kamerası `bCaptureEveryFrame = true` + üst katman `Level Sequence` `Play Rate` yavaşlatma; aynı `RenderTarget` sağ üst HUD çerçevesiyle de paylaşılabilir).
4. `BP_EarlyExitTrigger` (`AdvancedPortalsSystemVFX` ile) ve `BP_TimeMachine` (etkileşimle dengesizliği durdurma / süre bitince patlama ve döngü reseti).
5. `WBP_HUD` (Sağ üstte Çatlak Çerçevesi etrafında **Dairesel "Zaman Tozu" Halkası** ana süre göstergesi + minimal nişangah + etkileşim ipucu + **Narrator ses & ekran altı altyazı alanı**).

### Devir Günlüğü (Handoff Log)

| Tarih | Kim | Tamamlanan İşler | Sıradaki Kişi / Ajan İçin Not |
| :--- | :--- | :--- | :--- |
| **2026-11-27** | **Abdii** | UE 5.6 `DustInTime` projesi, `.gitignore`, `proje-yöneticisi.bat`, ilk GitHub push (`main`) tamamlandı. | Sıradaki: Abdii `abdii` branch'ine geçip zemin ve tasarımı kilitleyecek. |
| **2026-11-28** | **Abdii** | Final hikaye (**Zaman Makinesi + Narrator altyazı**), `3 → 2 → 1` mekanik zinciri ve UE 5.6 doğrulamalı 3 katman asset listesi (`0 / 100000 / 200000`) kilitlendi. | Sıradaki: Abdii `AssetStaging`'den `Migrate` + `L_MainPersistent` içinde 3 geniş katman kurulumunu yapacak. |

## 1. Proje Özeti ve Kısıtlar

* **Oyun Adı:** **Dust in Time** *(Teknik / Repo / `.uproject` Adı: `DustInTime`)*
* **Tema:** "Zaman Kısıtlı"
* **Motor & Altyapı:** Unreal Engine **5.6** · **Saf Blueprint** · **First Person Template** *(ek MCP/Python eklentisi kullanılmayacak)*
* **Toplam Süre:** 48 saat *(kapsam acımasızca dar tutulmalı)*
* **Ekip:** 2 kişi (**Abdii** ve **Rojo**)
* **Sürüm Kontrolü:** GitHub (proje kökündeki [proje-yöneticisi.bat](file:///c:/zzzzz/Random/KOD/IucSandboxGamejam/proje-yöneticisi.bat) ve [.gitignore](file:///c:/zzzzz/Random/KOD/IucSandboxGamejam/.gitignore) ile)

## 2. Kesinleşmiş Tasarım ve Hikaye (Locked Decisions)

### 2.1. Hikaye, Ton ve Narrator Sunumu

* **Bilimsel Tesis & Zaman Makinesi:** İki bilim insanı (oyuncu ve ortağı/eşi/sevdiği) bir bilimsel tesiste **zaman makinesi** geliştirirken (hafif esprili, samimi "çılgın bilim insanları" tonu + gerçek gerilim) deneyde bir **dengesizlik** başlar ve makine kritik patlama sürecine girer.
* **Narrator (Ses + Altyazı):** Ortağımız/sevdiğimiz kişi telsiz ve uzay-zaman çatlağı üzerinden tüm oyun boyunca **Narrator** olarak ses + ekran altı altyazıyla bize rehberlik eder.
* **Olasılık Çatlağı Mantığı ("Dust in Time"):** İlk patlama seni görünüşte rastgele, ama aslında üst katmandaki sorunu çözmeni sağlayacak izlere ve düzeltmelere en yakın katmanlara (olasılık yankılarına) savurur:
  > *"Çatlak seni rastgele savurmadı… zaman kırıldığında, bu patlamayı durdurabilecek izlere en yakın katmanlara çekildin."*

### 2.2. Tür, Kamera ve Rig Kısıtı

* **Kamera:** First-Person (**FPS**), 3D.
* **Rig/Animasyon Kısıtı:** 48 saatlik kapsamda zaman kaybı ve kalite riski yaratmamak için sahnede rig'li/animasyonlu 3D insan karakter veya rig'li robot kol kullanılmaz.
* **Rig'siz Gerçekçi Mekanik:** Zaman makinesi üzerindeki hareketli kalkanlar/pistonlar + `LED_Generator` ışıkları + Niagara kıvılcımları tamamen `Static Mesh` transformu ve `Level Sequence` (`Play Rate`) ile canlandırılır.
* **Katman Bazlı Sanat Stili:** 3 katman, gerçekçiden (`Sci-Fi Bio Laboratory`) → stilize/low-poly'ye (`Modular Low Poly Factory`) → soyut zaman çekirdeğine (`The Orb`) doğru uzaklaşan 3 farklı geniş alandan oluşur.

### 2.3. Çekirdek Oyun Akışı & `3 → 2 → 1` Çözüm Zinciri

1. **Açılış (Sadece İlk Tur):** Oyuncu Katman 1'de (`Sci-Fi Bio Laboratory`) başlar; zaman makinesi yüksek hızda arıza verip patlar, çatlak açılır ve bilinç **Katman 3'e** fırlatılır.
2. **Katman 3 (En Derin Katman — `The Orb` · 6x Yavaş · Varsayılan 120 sn):**
   * Zaman neredeyse durmuştur. Narrator'ın açıklaması + ortamdaki temel kural + `The Orb` yüzeyindeki dev çatlak penceresinden Katman 2'nin 6x yavaş çekim gözlemiyle **Katman 2'de neyi düzeltmesi gerektiğini** öğrenir *(yavaş çekim olay yakalama şart değil, görsel ve mekanik olarak destekleyici katman olarak kullanılır)*.
3. **Katman 2 (Orta Katman — `Modular Low Poly Factory` · 3x Yavaş · Varsayılan 60 sn):**
   * Katman 3'te öğrendiği bilgiyle buradaki **sinyal/gözlem düzeneğini düzeltir** → gökyüzündeki dev çatlak (ve sağ üst HUD çerçevesi) üzerinden Katman 1'i 3x yavaş çekimde gözlemler ve Zaman Makinesi'nin yüksek hızlı arıza/şalter sırasını veya prosedürünü çözer.
4. **Katman 1 (Gerçek Dünya — `Sci-Fi Bio Laboratory` · 1x Gerçek Zaman · Varsayılan 20 sn):**
   * Katman 2'de öğrendiği kesin sıra ve prosedürle zaman makinesindeki fiziksel şalter/röle/kapatma kolunu indirip dengesizliği durdurur.
5. **Erken Yukarı Çıkış (`AdvancedPortalsSystemVFX`):** Önceki döngülerde bir katmanın bilgisini zaten çözmüş olan oyuncu, her alt katmandaki tek yönlü çatlak portalından erken yukarı çıkar. Harcanmayan gerçek saniyeler üst katmanlara (özellikle Katman 1'deki zaman makinesi süresine) ek süre olarak kalır.

### 2.4. Zaman Matematiği, Süre Göstergesi ve Gökyüzü Çatlağı

* **Ortak Akan Sayaç:** Tüm katmanlar Katman 1'deki zaman makinesinin tek bir merkezi geri sayımını paylaşır. Her alt katmanda bu sürenin akışı farklı çarpanlarla yavaşlar (**20 sn / 60 sn / 120 sn — 1x / 3x / 6x**; `GM_TimeLoop` üzerinde kolayca ayarlanabilir).
* **Ana Süre Göstergesi — Dairesel "Zaman Tozu" Halkası (`WBP_HUD`):** Klasik dijital sayaç yerine ekranın sağ üstündeki çatlak çerçevesinin etrafında eriyip kapanan bir **Dairesel "Zaman Tozu" Halkası** (Radial Progress Bar) ana süre göstergesi olarak kullanılır.
* **İşitsel Zaman Hızı (Ek Destek):** Ana gösterge olmamakla birlikte, katman hızına göre temposu değişen **Saat Tik-Tak / Kalp Atışı** (`1x / 3x / 6x`) atmosferik destek olarak eklenir.
* **Tam Sıfırlanma + Bilgi Taşıma:** Süre dolup patlama gerçekleştiğinde dünya tamamen başa sarar; ilerleme **oyuncunun öğrendiği bilgiyle** (*Outer Wilds / Twelve Minutes* mantığı) taşınır.
* **Üst Katman Çatlağı (`BP_SkyRift` + `Level Sequence` `Play Rate`):** `Global Time Dilation` kullanılmaz. Duvarda TV/monitör yerine alt katmanların **gökyüzünde / `The Orb` yüzeyinde dev bir çatlak penceresi** (`SceneCapture2D` 512×512 + `AdvancedPortalsSystemVFX` halkası; aynı `RenderTarget` sağ üst HUD çerçevesiyle paylaşılabilir) üst katmanı gösterir. Üst katmandaki otomatik olay `Level Sequence`'in `Play Rate` değeri yavaşlatılarak izlenir *(yavaş çekimde ipucu yakalama zorunlu darboğaz değil, güçlü opsiyonel/destekleyici katmandır)*.

## 3. Doğrulanmış UE 5.6 Asset & Geniş Alan Kuralları

### 3.1. Asset Güvenlik Notları (Teknik Taramadan Geçmiş Liste)

* **Katman 1 — `Sci-Fi Bio Laboratory`** *(UE 5.0–5.8 uyumlu, 120 modüler mesh)*:
  * 291k vert'lik 3 ağaç mesh'i **alınmayacak**; dokular 1K'ya çekilecek.
  * Ek: Yerel **`LED_Generator`** (`Substance` dosyası hariç yalnızca `M_Led`/`MI_Led` materyalleri) + `Realistic Lab`'den 3–5 küçük cihaz (4K dokuları 1K yapılacak).
* **Katman 2 — `Modular Low Poly Factory [Desktop & Mobile]`** *(UE 5.2–5.7 uyumlu, 69 mesh, 2 materyal, 2× 1024px doku)*:
  * Repo için en hafif ve en temiz geniş alan paketi.
* **Katman 3 — `SciFi Dark Fantasy Environment — 'The Orb'`** *(UE 5.4–5.8 uyumlu, 39 mesh + Orb + Niagara FX)*:
  * Kompakt ve atmosferik soyut merkez alanı.
* **Ortak VFX:** Yerel **`AdvancedPortalsSystemVFX`** (`BP_Portal_1..10`, ~0,1 MB/adet) — Erken Çıkış portalları için.
* **Kullanılmayacaklar:** `6 Axis Industrial Robot Arm` (FBX-only, rig'siz tek mesh), `Display Terminal` (GLB-only), `Flying Fantasy Town` (443 doku, çok ağır), `Chaotic_Skies` terrain haritaları (tanesi 540+ MB).

### 3.2. Geniş Alan Kurulum Kuralları (Tek Level İçinde 3 Biyom)

* **Mesafe:** 3 katman birbirini ufukta görmesin diye `100.000` birim (1 km) aralıklarla yerleştirilir (`(0,0,0)`, `(0,100000,0)`, `(0,200000,0)`).
* **Gökyüzü & Işık Çakışmasını Önleme:** Global `SkyAtmosphere`/`SkyLight` yerine her katmanda kendi **SkySphere kubbesi** (içe bakan küre + katmana özel materyal) ve kendi **Lighting Channel**'ı (`Channel 0 / 1 / 2`) veya bölgesel ışıklar kullanılır.
* **Post-Process:** Her katman kendi **`PostProcessVolume` (`Infinite Extent (Unbound)` KAPALI)** alanına sahiptir.
* **Oynanabilir Odak:** Görsel olarak geniş, yürünebilir alan korkuluk/duvar/`BlockingVolume` ile kompakt tutulur (özellikle Katman 1'de `BP_TimeMachine` ve etkileşimlere 3–5 saniyede ulaşılabilmeli).

## 4. Ekip Görev Dağılımı ve Git İş Akışı

| Rol | Sorumlu Üye | Sorumluluk Alanları |
| :--- | :--- | :--- |
| **Tasarım, Sanat & Ses** | **Abdii** | Fikir ve genel yapı, 3 geniş alanın kurulumu, asset `Migrate` yönetimi, görsel/ışık/SkySphere düzeni, `Level Sequence` sahnelemeleri, ses/telsiz/narrator metinleri. |
| **Mekanik & Altyapı** | **Rojo** | Merkezi zamanlayıcı (`MasterTimer`), katman geçiş sistemi (`3 → 2 → 1` + erken çıkış), `Level Sequence` `Play Rate` senkronizasyonu, `BP_SkyRift` (`SceneCapture2D`) sistemi, etkileşim mekanikleri, `WBP_HUD` (Dairesel Zaman Tozu Halkası + altyazı), paketleme. |

### Git Branch + PR ve Çakışmasız Çalışma Kuralları

* **Branch + PR Akışı (Zorunlu):** Doğrudan `main` dalına push yapılmaz.
  * **Abdii:** `abdii` (veya `abdii/<görev>`) dalında çalışır → push → GitHub'da `main`'e PR açar.
  * **Rojo:** `rojo` (veya `rojo/<görev>`) dalında çalışır → push → GitHub'da `main`'e PR açar.
  * Yeni açılan bir branch'in ilk push'u terminalden `git push -u origin <branch>` ile bağlandıktan sonra [proje-yöneticisi.bat](file:///c:/zzzzz/Random/KOD/IucSandboxGamejam/proje-yöneticisi.bat) sorunsuz çalışır (`git merge origin/main` + `git push`).
* **Abdii** ve **Rojo** sırayla (turn-based PR akışıyla) çalışır; aynı anda aynı `.uasset`/`.umap` dosyası üzerinde çalışılmaz.
* Mekanik mantığı ayrı Blueprint sınıflarında (`Core/`, `Systems/`) veya `ActorComponent`'lerde tutulur; `L_MainPersistent` içindeki aktörler World Outliner'da `Layer1_Real`, `Layer2_Mid`, `Layer3_Deep` klasörleriyle düzenli ayrılır.

## 5. Kurulum ve Teknik Kısıtlar

### 5.1. Repo ve Proje Başlangıç Kurulumu

1. **Unreal Engine 5.6 Projesi:** `DustInTime` adıyla UE 5.6 **First Person (Blueprint)** projesi açılır (Starter Content ve Raytracing kapalı).
2. **`.gitignore`:** `Saved/`, `Intermediate/`, `DerivedDataCache/`, `Binaries/`, `Build/`, `.vs/`, `*.sln`, `ue_path.local.txt` hariç tutulur.
3. **`proje-yöneticisi.bat`:** Orijinal menü yapısı korunmuştur; yalnızca `UE_5.6` ve `DustInTime.uproject` için uyarlanmıştır (`-EnableRemoteExecution` kaldırılmıştır).

### 5.2. GitHub Boyut ve Performans Kısıtları

* **GitHub 100 MB Dosya Limiti & `Migrate` Kuralı:** Paketler asla doğrudan `DustInTime`'a eklenmez. Geçici boş `AssetStaging` projesinden **Asset Actions → Migrate** ile yalnızca kullanılan mesh/materyaller alınır, 4K dokular `Max Texture Size: 1024` yapılır.
* **Gökyüzü Çatlağı Performansı (`SceneCapture2D`):**
  * `RenderTarget` çözünürlüğü **512x512** tutulmalı.
  * Çatlak materyali `Unlit` + kenar maskesi/parazit efekti ile stilize edilmeli (hem `BP_SkyRift` hem sağ üst HUD çerçevesi aynı `RenderTarget`'ı sıfır ek maliyetle paylaşabilir).
  * Kullanılmayan katmanların `SceneCapture2D` bileşenleri `bCaptureEveryFrame = false` ile kapatılmalı (sadece oyuncunun bulunduğu katmanın izlediği üst katman kamerası aktif olmalı).

### 5.3. Hedef Unreal Engine 5.6 Proje İskeleti

```text
Content/
└── _Game/
    ├── Core/
    │   ├── GM_TimeLoop          (MasterTimer, döngü ve katman geçiş yönetimi)
    │   ├── GI_LoopState         (İlk ölüm bayrağı gibi döngüler arası minimal durum)
    │   ├── BP_PlayerFPS         (Hareket + LineTrace Etkileşim)
    │   └── BPI_Interactable     (Ortak Etkileşim Interface'i)
    ├── Systems/
    │   ├── BP_SkyRift           (Gökyüzü / Orb Dev Çatlak Penceresi + SceneCapture2D 512x512)
    │   ├── BP_EarlyExitTrigger  (AdvancedPortalsSystemVFX + üst katmana erken geçiş)
    │   └── BP_TimeMachine       (Katman 1 ana hedefi — zaman makinesi)
    ├── Layers/
    │   ├── Layer1_Real/         (Art + Sequences + Gameplay)
    │   ├── Layer2_Mid/          (Art + Sequences + Gameplay)
    │   └── Layer3_Deep/         (Art + Sequences + Gameplay)
    ├── Maps/
    │   └── L_MainPersistent     (3 geniş katmanı 0 / 100000 / 200000 koordinatlarında tutan tek ana harita)
    ├── UI/
    │   └── WBP_HUD              (Sağ üst Çatlak Çerçevesi + Dairesel Zaman Tozu Halkası, reticle, etkileşim ipucu, Narrator altyazı)
    └── Audio/
        └── (Katman bazlı ambiyans, Tik-Tak / kalp atışı, alarm, geçiş SFX, Narrator telsiz sesleri)
```

## 6. Fazlar ve Yol Haritası

1. **Faz 0 — Hızlı Kilit (Tamamlandı):** Proje adı (`Dust in Time` / `DustInTime`), UE 5.6 Saf Blueprint kararı, Zaman Makinesi + Narrator hikayesi, `3 → 2 → 1` zinciri ve doğrulanmış asset listesi kilitlendi.
2. **Faz 1 — Altyapı & Repo Kurulumu (Tamamlandı):** UE 5.6 projesi oluşturuldu, GitHub (`KurdoJotaro/DustInTime`) bağlantısı ve ilk temiz push yapıldı.
3. **Faz 2 — Dikey Dilim (Vertical Slice - Öncelik 1):**
   * `Abdii`: `Content/_Game/` klasörleri + `AssetStaging` üzerinden hafif `Migrate` + `L_MainPersistent` içinde 3 geniş katman zemini (`0 / 100000 / 200000`), `Spawn_L1/L2/L3`, gökyüzü/Orb çatlağı konumu ve yer tutucular.
   * `Rojo`: `MasterTimer` (`20/60/120 sn`), ilk ölüm → `3 → 2 → 1` geçişi + `BP_EarlyExitTrigger`, `BP_SkyRift` (`SceneCapture2D` + `Level Sequence` `Play Rate`), `BPI_Interactable`, `BP_TimeMachine` ve `WBP_HUD` (Dairesel Zaman Tozu Halkası + altyazı).
4. **Faz 3 — Sıralı/Temiz Üretim:** Dikey dilim çalıştıktan sonra **Abdii** ortam/ses/sequencer/narrator sahnelemelerini, **Rojo** ise bulmaca ve sistem mekaniklerini sırayla `abdii` / `rojo` branch'leri ve PR akışıyla tamamlar.
