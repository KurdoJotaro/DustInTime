# Dust in Time — Tasarım, Kurulum ve Ortak Devir Panosu

> **Ajan Çalışma Kuralı (UE 5.6 Güvenlik Protokolü — ZORUNLU):**
> * UE 5.6 için MCP köprüsü kullanılmayacaktır. **Python/MCP ile `.uasset`, `.umap` veya Blueprint enjeksiyonu/oluşturması KESİNLİKLE YASAKTIR** (motor çökmesi riski).
> * Ajanın görevi; Unreal Editor UI üzerinden adım adım rehberlik etmek, Blueprint node/mimari tasarımı sunmak, dosya çakışmalarını önlemek, Git iş akışını desteklemek ve **bu dosyayı her push öncesi güncel tutmaktır**.
> * **Ortak İletişim:** Abdii, Rojo ve her iki tarafın ajanları birbirleriyle bu dokümandaki **Canlı Durum ve Devir Panosu** üzerinden haberleşir.

## 0. Canlı Durum ve Devir Panosu (Abdii ↔ Rojo Relay)

* **Mevcut Faz (2026-11-28):** **Rojo Faz 4 — kısmi mekanik dikey dilim.** Checklist 1–4 ve erken çıkış portalı (5.1–5.4) tamamlandı ve PIE testleri başarılı. Sonraki görev: `BP_TimeMachine` (5.5). Faz 4 henüz tamamlanmadı.
* **Çalışma Düzeni:** Rojo, `main` üzerindeki `93ae789` tabanından açılan `rojo` branch'inde bugünkü mekanik çalışmasını kaydediyor. Bu kısmi ilerleme `rojo → main` PR akışıyla paylaşılacak; merge ve yeni çalışma sırası ayrıca koordine edilecek. Ortak harita ve Config aynı anda iki kişi tarafından düzenlenmemeli.
* **Git Akışı (Branch + PR):** Doğrudan `main`'e push yapılmaz. **Abdii** (`abdii` / `abdii/<görev>`) ve **Rojo** (`rojo` / `rojo/<görev>`) kendi branch'lerinde çalışır, pushlar ve GitHub üzerinden `main`'e **Pull Request (PR)** açar.

### Dosya / Klasör Sahipliği Kilidi (Zero-Conflict Contract)

| Alan / Klasör | Sahibi | Not |
| :--- | :--- | :--- |
| `Layers/*/Art/`, `Layers/*/Sequences/`, `SharedArt/`, `Audio/` | **Abdii** | Görsel ortam, ışık, SkySphere/PostProcess, ortak VFX/gökyüzü, ses ve Sequencer sahnelemeleri |
| `Core/`, `Systems/`, `UI/`, `Layers/*/Gameplay/` | **Rojo** | Timer, katman geçişi, `BP_SkyRift`, etkileşim, Zaman Makinesi (`BP_TimeMachine`), HUD |
| `Maps/L_MainPersistent`, `Config/*.ini`, `DustInTime.uproject` | **Ortak** | Sırayla (turn-based PR) düzenlenir; sahne içi düzen Outliner klasörleriyle sağlanır |

### Katman Koordinat ve İsimlendirme Sözleşmesi (Abdii ↔ Rojo Arayüzü)

* **Tek Ana Harita:** `L_MainPersistent` *(Sublevel yok; 3 geniş katman tek harita içinde **1 km (`100.000` birim)** aralıkla ve World Outliner klasörlerinde — `Layer1_Real`, `Layer2_Mid`, `Layer3_Deep` — tutulur).*
* **Katman Koordinatları, Spawn Etiketleri & Aktarılan Paketler (`Content/_Game/`):**
  * **Katman 1 (Gerçek Dünya — Bilimsel Tesis):** `(0, 0, 0)` · Spawn etiketi: `Spawn_L1` (`PlayerStart1`) · `Layer1_Real/Art/`: **`SciFi_BioLaboratory`**, **`LED_Generator`**, **`M_Sky_L1`**
  * **Katman 2 (Orta Katman — Stilize Yankı):** `(0, 100000, 0)` · Spawn etiketi: `Spawn_L2` (`PlayerStart2`) · `Layer2_Mid/Art/`: **`Factory_LP`**
  * **Katman 3 (En Derin Katman — Soyut Çatlak):** `(0, 200000, 0)` · Spawn etiketi: `Spawn_L3` (`PlayerStart3`) · `Layer3_Deep/Art/`: **`Env_SciFi`** *(The Orb)*
  * **Ortak Görsel / VFX (`SharedArt/`):** **`AbsorbtionFX`**, **`AdvancedPortalsSystemVFX`**, **`Chaotic_Skies`**

### `L_MainPersistent.umap` İçine Yerleştirilen Aktörler ve Yer Tutucular (`Outliner`: 22 Aktör)

> **Not:** Yer tutucuların kesin konum ve rotasyonları sahne kurulumuna göre değişebileceği için buraya sabit koordinat yazılmamıştır; Rojo doğrudan `L_MainPersistent.umap` içindeki aşağıdaki aktör isimlerinin transform'unu referans almalıdır. `PlayerStart1`, `PlayerStart2`, `PlayerStart3` aktörlerinin **`Actor Tag`** değerleri sırasıyla `Spawn_L1`, `Spawn_L2`, `Spawn_L3` olarak hedeflenmiştir (ışınlamada Tag veya doğrudan ilgili `PlayerStart` referansı kullanılabilir).

| Outliner Klasörü | Yer Tutucu Aktör (Tipi) | Katman İskelet Aktörleri |
| :--- | :--- | :--- |
| **`Layer1_Real`** | `PH_TimeMachine` (`StaticMeshActor`), `PH_Cam_L1` (`CameraActor`) | `PlayerStart1` (`Spawn_L1`), `Plane1`, `Sphere1`, `PointLight`, `PostProcessVolume1` |
| **`Layer2_Mid`** | `PH_SkyRift_L2` (`StaticMeshActor`), `PH_EarlyExit_L2` (`StaticMeshActor`), `PH_Cam_L2` (`CameraActor`) | `PlayerStart2` (`Spawn_L2`), `Plane2`, `Sphere2`, `PointLight2`, `PostProcessVolume2` |
| **`Layer3_Deep`** | `PH_SkyRift_L3` (`StaticMeshActor`), `PH_EarlyExit_L3` (`StaticMeshActor`) | `PlayerStart3` (`Spawn_L3`), `Plane3`, `Sphere3`, `PointLight3`, `PostProcessVolume3` |

### Abdii'nin Aktif Görevleri

1. ~~**Faz 1 (Harita & İzolasyon):** `Content/_Game/` klasörleri, tek harita `L_MainPersistent`, global atmosfer temizliği, Outliner klasörleri (`Layer1_Real/Layer2_Mid/Layer3_Deep`), `Spawn_L1/L2/L3`, geçici zeminler, `Unbound=False` `PostProcessVolume`'ler, `Unlit + Two Sided` SkySphere'ler ve yerel ışıklar + `abdii` branch.~~ **(Tamamlandı ✅)**
2. ~~**Faz 2 (Asset Ayıklama & Aktarım):** `AssetStaging` temizliği, 7 paketin (`SciFi_BioLaboratory`, `LED_Generator`, `Factory_LP`, `Env_SciFi`, `AbsorbtionFX`, `AdvancedPortalsSystemVFX`, `Chaotic_Skies`) `Migrate` + editör içi taşıma + `Fix Up Redirectors` + `Maximum Texture Size = 1024` işlemleri.~~ **(Tamamlandı ✅)**
3. **Faz 3 (Devam Edecek — Ortam Detayı & Bulmaca):** `PH_...` yer tutucuları `L_MainPersistent.umap` içine yerleştirildi ve PR #1 merge edildi ✅; Rojo mekanik dikey dilimi bitirdikten sonra Abdii 3 geniş ortamı görsel olarak detaylandıracak, `Level Sequence` sahnelemelerini kuracak ve bulmaca detayını netleştirecek.

### Rojo — Uygulanan Sistemler (2026-11-28)

| Dosya / Sistem | Mevcut durum |
| :--- | :--- |
| `Content/_Game/Core/GI_LoopState` | `LoopCount`, `CurrentLayer`, `bIsMachineStabilized`, `bHasSeenIntroExplosion`; `ResetLoopState` ile oturum başlangıcı. |
| `Content/_Game/Core/GM_TimeLoop` | `TeleportToLayer`, `StartLayer(TargetLayer, BonusTime)`, `UpdateTimer`, `CalculateTransferTime`, `CompleteLayerTransition`, `HandleTimeExpired`, `TriggerExplosion`, `RequestEarlyExit`, `TriggerVictory`. |
| `Content/_Game/Core/BP_DustCharacter`, `PC_DustPlayer` | First Person şablonundan türetildi. Sprint 450/750 cm/s; 300 cm Visibility Line Trace, 0.05 sn etkileşim Timer'ı; sol tıkta yeniden tarama. |
| `Content/Input/IA_Sprint`, `IA_Interact`, `IMC_Default` | Left Shift ve Left Mouse Button mapping'leri. |
| `Content/_Game/Systems/BPI_Interactable` | `Interact(Interactor: Actor)` ve `GetInteractPrompt() → Text`. |
| `Content/_Game/Systems/BP_EarlyExitTrigger` | Instance Editable `TargetLayer`, `PromptText`; sol tıkla `RequestEarlyExit` çağrısı; Box Collision ve görsel Child Actor ayrımı. Görsel aktörün collision'ı kapatılır. |
| `Content/_Game/Maps/L_MainPersistent`, `Config/DefaultEngine.ini` | Spawn Actor Tag'leri, L2/L3 erken çıkış yerleşimleri, GM/GI yapılandırması. |

* **Sayaç:** 20/60/120 sn temel süre; 0.05 sn Timer, `LayerEndTime - GetGameTimeInSeconds()` ile kalan süre. `StartLayer` pozitif bonusu temel süreye ekler. Global Time Dilation kullanılmaz.
* **Döngü:** L1 süre sonu → geçici patlama mesajı ve 0.8 sn Delay → L3 → L2 → L1. `LoopCount` yalnızca L2 → L1 başarılı geçişinde artar. Başlangıç L1'dir. Erken çıkış yalnızca L3 → L2 veya L2 → L1; bonus oranları sırasıyla 1/2 ve 1/3. Süre sonu geçişlerinde ve patlamada bonus sıfırdır.
* **Kazanma:** `TriggerVictory`, yalnızca aktif sayaçla ve süre dolmadan L1'de çalışır; GI kazanma bayrağını ayarlar, kalan süreyi saklar ve MasterTimer'ı durdurur. Gerçek zaman makinesi/bulmaca henüz bağlı değildir.
* **Doğrulama:** PIE'da otomatik döngü, erken/geçersiz geçiş, bonus aktarımı, kazanma, sprint, raycast ve portal etkileşimi testleri başarılı olarak bildirildi. Son yerel log taramasında `Blueprint Runtime Error`, `Accessed None`, `Script Stack`, `LogBlueprint: Error`, `LogLinker: Error` eşleşmesi bulunmadı.
* **Bekleyen:** `BP_TimeMachine` (`Layer1_Real/Gameplay`), gerçek bulmaca, `BP_SkyRift`, Level Sequence Play Rate entegrasyonu, `WBP_HUD` (crosshair, radial timer, prompt ve altyazı), gerçek patlama efektleri/ses, fiziksel dünya sıfırlama ve final entegrasyon/paketleme. Şimdilik debug mesajları kullanılır; başlangıçtaki 0.2 sn Delay geçici çözümdür.

### Rojo'nun Görev Kuyruğu (Hedef Kapsam)

> **Not:** Bu liste hedef kapsamı gösterir; tamamlanan ve bekleyen maddeler yukarıdaki güncel durum tablosunda ayrılmıştır.

1. `GI_LoopState` (`bHasSeenIntroExplosion`) ve `GM_TimeLoop` (`MasterTimer`): Döngü sırası **`L1 → Patlama → L3 → L2 → L1`**; süreler ve zaman çarpanları **Layer 1 = `20 sn` (`1x` / `PlayRate 1.0`)**, **Layer 2 = `60 sn` (`3x` / `PlayRate 0.333`)**, **Layer 3 = `120 sn` (`6x` / `PlayRate 0.166`)** + erken çıkış kalan süre aktarımı.
2. `BPI_Interactable` + `BP_DustCharacter`: Sıfırdan kurmak yerine şablondaki `Content/FirstPerson/Blueprints/BP_FirstPersonCharacter` ve `Content/Input/` (`IMC_Default`, `IMC_MouseLook`, `IA_Move`, `IA_Look`, `IA_Jump`) temeli üzerine kurulur; **Shift ile koşma**, ekran ortasında **nokta crosshair**, etkileşilebilir objeye bakınca ve **Sol Tık (LMB)** yapınca LineTrace etkileşimi.
3. `BP_SkyRift`: **512×512 `RenderTarget`**, **`24 FPS` Timer ile güncelleme** (`bCaptureEveryFrame = false` + Timer üzerinden `CaptureScene()`), aynı anda **yalnızca aktif katmanın üst kamerası açık**:
   * **Katman 2'deyken aktif:** `PH_Cam_L1 → PH_SkyRift_L2` (Katman 1'i gösterir)
   * **Katman 3'teyken aktif:** `PH_Cam_L2 → PH_SkyRift_L3` (Katman 2'yi gösterir)
   * Üst katman `Level Sequence` `Play Rate` senkronizasyonu (`1.0 / 0.333 / 0.166`).
4. `BP_EarlyExitTrigger` (`PH_EarlyExit_L2`, `PH_EarlyExit_L3` konumlarında `AdvancedPortalsSystemVFX` ile) ve `BP_TimeMachine` (`PH_TimeMachine` konumunda etkileşimle durdurma / süre bitince patlama ve döngü reseti).
5. `WBP_HUD`: Ekran ortasında **nokta crosshair**, sağ üstte Çatlak Çerçevesi etrafında **Dairesel "Zaman Tozu" Halkası** ana süre göstergesi, etkileşim ipucu + **Narrator ses & ekran altı altyazı alanı**.

### Devir Günlüğü (Handoff Log)

| Tarih | Kim | Tamamlanan İşler | Sıradaki Kişi / Ajan İçin Not |
| :--- | :--- | :--- | :--- |
| **2026-11-27** | **Abdii** | UE 5.6 `DustInTime` projesi, `.gitignore`, `proje-yöneticisi.bat`, ilk GitHub push (`main`) tamamlandı. | Sıradaki: Abdii `abdii` branch'ine geçip zemin ve tasarımı kilitleyecek. |
| **2026-11-28** | **Abdii** | Final hikaye (**Zaman Makinesi + Narrator altyazı**), `3 → 2 → 1` mekanik zinciri ve UE 5.6 doğrulamalı 3 katman asset listesi (`0 / 100000 / 200000`) kilitlendi. | Sıradaki: Abdii `AssetStaging`'den `Migrate` + `L_MainPersistent` içinde 3 geniş katman kurulumunu yapacak. |
| **2026-11-28 (Faz 1-2)** | **Abdii** | `L_MainPersistent` katman iskeleti, 7 paket ayıklanıp `Migrate` + `Fix Up Redirectors` + `Max Texture Size=1024` tamamlandı (`Content/_Game`: 816 dosya / ~1,04 GB, 0 log/redirector hatası, >80 MB dosya yok; `abdii` yerel commit `46597f1`). | Sıradaki: Abdii Faz 3 / `PH_...` yer tutucularını tamamlayacak. |
| **2026-11-28 (PR #1)** | **Abdii** | `L_MainPersistent.umap` içine `PH_TimeMachine`, `PH_Cam_L1/L2`, `PH_SkyRift_L2/L3`, `PH_EarlyExit_L2/L3` eklendi; döngü (`L1 → Patlama → L3 → L2 → L1`), `PlayRate` (`1.0 / 0.333 / 0.166`), `Shift` + nokta crosshair + `Sol Tık (LMB)` ve `24 FPS Timer` `BP_SkyRift` kuralları kilitlendi; **`PR #1` (`32e89ae`) ile `main`'e merge edildi**. | **Sıradaki (Rojo):** `main`'den `rojo` branch'ini açıp `L_MainPersistent.umap` ve `PH_...` aktörleri üzerinden Faz 4 mekaniklerine başlayabilir. |
| **2026-11-28 (Faz 4 — kısmi)** | **Rojo** | GI/GM, zaman döngüsü, oranlı bonus, kazanma altyapısı, sprint, raycast/Interface ve erken çıkış portalları; PIE testleri başarılı. | Sonraki görev `BP_TimeMachine` (5.5). SkyRift, HUD, Sequence, bulmaca ve dünya reseti bekliyor. Kısmi PR ve çalışma sırası ekipçe koordine edilecek. |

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

### 2.2. Tür, Kamera, Kontroller ve Rig Kısıtı

* **Kamera:** First-Person (**FPS**), 3D.
* **Hareket & Etkileşim Kontrolleri (Kesin):**
  * **Koşma:** **`Shift`** tuşu ile koşma.
  * **Nişangah:** Ekran ortasında sade **nokta crosshair**.
  * **Etkileşim:** Etkileşilebilir bir objenin üzerine gelip/bakıp **Sol Tık (LMB)** yapıldığında etkileşim tetiklenir.
* **Rig/Animasyon Kısıtı:** 48 saatlik kapsamda zaman kaybı ve kalite riski yaratmamak için sahnede rig'li/animasyonlu 3D insan karakter veya rig'li robot kol kullanılmaz.
* **Rig'siz Gerçekçi Mekanik:** Zaman makinesi üzerindeki hareketli kalkanlar/pistonlar + `LED_Generator` ışıkları + Niagara kıvılcımları tamamen `Static Mesh` transformu ve `Level Sequence` (`Play Rate`) ile canlandırılır.
* **Katman Bazlı Sanat Stili:** 3 katman, gerçekçiden (`Sci-Fi Bio Laboratory`) → stilize/low-poly'ye (`Modular Low Poly Factory`) → soyut zaman çekirdeğine (`The Orb`) doğru uzaklaşan 3 farklı geniş alandan oluşur.

### 2.3. Çekirdek Oyun Akışı & `L1 → Patlama → L3 → L2 → L1` Döngüsü

* **Kesin Döngü Sırası:** **`L1 → Patlama → L3 → L2 → L1`**
1. **Açılış (Sadece İlk Tur):** Oyuncu Katman 1'de (`Layer1_Real`) başlar; zaman makinesi yüksek hızda arıza verip patlar, çatlak açılır ve bilinç **Katman 3'e** fırlatılır.
2. **Katman 3 (En Derin Katman — `Layer3_Deep` · `120 sn` · `6x` / `PlayRate 0.166`):**
   * Zaman neredeyse durmuştur. Narrator'ın açıklaması + ortamdaki temel kural + `PH_SkyRift_L3` (`The Orb` yüzeyindeki dev çatlak penceresi) üzerinden Katman 2'nin yavaş çekim gözlemiyle **Katman 2'de neyi düzeltmesi gerektiğini** öğrenir *(yavaş çekim olay yakalama şart değil, görsel ve mekanik olarak destekleyici katman olarak kullanılır)*.
3. **Katman 2 (Orta Katman — `Layer2_Mid` · `60 sn` · `3x` / `PlayRate 0.333`):**
   * Katman 3'te öğrendiği bilgiyle buradaki **sinyal/gözlem düzeneğini düzeltir** → `PH_SkyRift_L2` (gökyüzündeki dev çatlak ve sağ üst HUD çerçevesi) üzerinden Katman 1'i 3x yavaş çekimde gözlemler ve Zaman Makinesi'nin yüksek hızlı arıza/şalter sırasını veya prosedürünü çözer.
4. **Katman 1 (Gerçek Dünya — `Layer1_Real` · `20 sn` · `1x` / `PlayRate 1.0`):**
   * Katman 2'de öğrendiği kesin sıra ve prosedürle zaman makinesindeki (`PH_TimeMachine`) fiziksel şalter/röle/kapatma kolunu **Sol Tık (LMB)** ile kullanıp dengesizliği durdurur.
5. **Erken Yukarı Çıkış (`AdvancedPortalsSystemVFX`):** Önceki döngülerde bir katmanın bilgisini zaten çözmüş olan oyuncu, her alt katmandaki tek yönlü çatlak portalından (`PH_EarlyExit_L3`, `PH_EarlyExit_L2`) erken yukarı çıkar. Harcanmayan süre üst katmanın zaman ölçeğine göre bonus olarak aktarılır: L3 → L2 için kalan sürenin yarısı (`R/2`), L2 → L1 için üçte biri (`R/3`). Bonus hedef katmanın temel süresine eklenir; önceki bonuslar da güncel kalan süreye dahildir. Otomatik süre sonu geçişlerinde ve L1 patlamasında bonus aktarılmaz. Portal yalnızca Sol Tık (LMB) ile kullanılır; temas otomatik geçiş başlatmaz.
* **Askıdaki Bulmaca Detayı:** `3 → 2 → 1` somut bulmaca mekaniği (pseudo-bilimsel + narrative destekli; gerekirse Blender MCP ile özel pivotlu şalter/jiroskop/boru üretimi) ortamlar gözle kurulduktan sonra kesinleştirilmek üzere şimdilik esnek bırakılmıştır.

### 2.4. Zaman Matematiği, Süre Göstergesi ve Gökyüzü Çatlağı

* **Ortak Akan Sayaç & Varsayılan Çarpanlar:** Tüm katmanlar Katman 1'deki zaman makinesinin tek bir merkezi geri sayımını paylaşır:
  * **Layer 1 (`Layer1_Real`):** **20 sn** (`1x` / **`PlayRate 1.0`**)
  * **Layer 2 (`Layer2_Mid`):** **60 sn** (`3x` yavaş / **`PlayRate 0.333`**)
  * **Layer 3 (`Layer3_Deep`):** **120 sn** (`6x` yavaş / **`PlayRate 0.166`**)
* **Ana Süre Göstergesi — Dairesel "Zaman Tozu" Halkası (`WBP_HUD`):** Klasik dijital sayaç yerine ekranın sağ üstündeki çatlak çerçevesinin etrafında eriyip kapanan bir **Dairesel "Zaman Tozu" Halkası** (Radial Progress Bar) ana süre göstergesi olarak kullanılır.
* **İşitsel Zaman Hızı (Ek Destek):** Ana gösterge olmamakla birlikte, katman hızına göre temposu değişen **Saat Tik-Tak / Kalp Atışı** (`1x / 3x / 6x`) atmosferik destek olarak eklenir.
* **Tam Sıfırlanma + Bilgi Taşıma:** Süre dolup patlama gerçekleştiğinde dünya tamamen başa sarar; ilerleme **oyuncunun öğrendiği bilgiyle** (*Outer Wilds / Twelve Minutes* mantığı) taşınır.
* **Üst Katman Çatlağı (`BP_SkyRift` + `Level Sequence` `Play Rate`):** `Global Time Dilation` kullanılmaz. Alt katmanların gökyüzünde / `The Orb` yüzeyinde dev bir çatlak penceresi (**`512x512 RenderTarget`**, **`24 FPS` Timer ile güncelleme**, aynı anda **yalnızca aktif katmanın üst kamerası açık**) üst katmanı gösterir. Üst katmandaki otomatik olay `Level Sequence`'in `Play Rate` değeri (`0.333` / `0.166`) yavaşlatılarak izlenir *(yavaş çekimde ipucu yakalama zorunlu darboğaz değil, güçlü opsiyonel/destekleyici katmandır)*.

## 3. Doğrulanmış UE 5.6 Asset & Geniş Alan Kuralları

### 3.1. Asset Güvenlik Notları (Doğrulanmış ve Aktarılmış Paketler)

* **Katman 1 — `SciFi_BioLaboratory` + `LED_Generator` + `M_Sky_L1` (`Layer1_Real/Art/`, ~357 MB):**
  * Bitkiler/kutular/`SkeletalMesh` ve `LED_Generator/Substance` ayıklandı; dokular `Maximum Texture Size = 1024` yapıldı *(diskteki kaynak boyutu ~357 MB, VRAM/build 1K)*.
* **Katman 2 — `Factory_LP` (`Layer2_Mid/Art/`, ~1,97 MB):**
  * `Modular Low Poly Factory [Desktop & Mobile]` — 69 mesh, 2 materyal, 2× 1024px doku; ultra hafif geniş alan.
* **Katman 3 — `Env_SciFi` (`Layer3_Deep/Art/`, ~381 MB):**
  * `SciFi Dark Fantasy Environment — 'The Orb'` — `Characters` (`Murdock`) ve ekstra `.umap` haritaları ayıklandı; dokular `1024` yapıldı.
* **Ortak Görsel / VFX (`SharedArt/`, ~322 MB):**
  * **`AbsorbtionFX`** (119,55 MB), **`AdvancedPortalsSystemVFX`** (94,65 MB — Erken Çıkış portalları & çatlak çerçevesi), **`Chaotic_Skies`** (107,38 MB — terrain/heightmap/haritalar ayıklandı, yalnızca gökyüzü materyal/dokuları alındı).
* **Harici Tutulanlar (Sızıntı Yok):** Ekstra `.umap` haritaları, `Env_SciFi/Characters` (`Murdock`), `Realistic Lab` (`Lab` 4K şişkinliği), BioLab bitkileri/kutuları/`SkeletalMesh`, `LED_Generator/Substance`, `Chaotic_Skies` terrain/heightmap, `6 Axis Industrial Robot Arm`, `Display Terminal`, `Flying Fantasy Town`, `Warehouse Environment`.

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
  * **Büyük Push / Clone İpucu (~1 GB):** Windows Git'te HTTP/2 + büyük `http.postBuffer` kilitlenmesini önlemek için tek seferlik `git config http.version HTTP/1.1` ayarlanması ve büyük `postBuffer` kullanılmaması önerilir.
* **Abdii** ve **Rojo** sırayla (turn-based PR akışıyla) çalışır; **Rojo doğrudan `L_MainPersistent.umap` üzerinden devam edebilir** (aynı anda aynı `.uasset`/`.umap` dosyası üzerinde çalışılmaz).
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
  * `bCaptureEveryFrame = false` yapılır; güncelleme **24 FPS Timer** (`CaptureScene()`) ile çalıştırılır.
  * Aynı anda **yalnızca aktif katmanın üst kamerası açık** tutulur (kullanılmayan katman kameralarının Timer'ı durdurulur).
  * Çatlak materyali `Unlit` + kenar maskesi/parazit efekti ile stilize edilmeli (hem `BP_SkyRift` hem sağ üst HUD çerçevesi aynı `RenderTarget`'ı sıfır ek maliyetle paylaşabilir).

### 5.3. Hedef Unreal Engine 5.6 Proje İskeleti

```text
Content/
└── _Game/
    ├── Core/
    │   ├── GM_TimeLoop          (MasterTimer: 20/60/120 sn, L1->Patlama->L3->L2->L1 yönetimi)
    │   ├── GI_LoopState         (İlk ölüm bayrağı gibi döngüler arası minimal durum)
    │   ├── BP_DustCharacter    (Shift koşma + LineTrace Sol Tık/LMB etkileşim)
    │   └── PC_DustPlayer        (First Person Player Controller alt sınıfı)
    ├── Systems/
    │   ├── BP_SkyRift           (Gökyüzü/Orb Çatlak Penceresi: 512x512 RT + 24 FPS Timer)
    │   ├── BP_EarlyExitTrigger  (AdvancedPortalsSystemVFX + üst katmana erken geçiş)
    │   └── BPI_Interactable     (Ortak Etkileşim Interface'i)
    ├── Layers/
    │   ├── Layer1_Real/         (Art: SciFi_BioLaboratory, LED_Generator, M_Sky_L1 + Sequences + Gameplay/BP_TimeMachine)
    │   ├── Layer2_Mid/          (Art: Factory_LP + Sequences + Gameplay)
    │   └── Layer3_Deep/         (Art: Env_SciFi + Sequences + Gameplay)
    ├── SharedArt/               (AbsorbtionFX, AdvancedPortalsSystemVFX, Chaotic_Skies)
    ├── Maps/
    │   └── L_MainPersistent     (3 geniş katmanı 0 / 100000 / 200000 ve PH_... aktörleriyle tutan tek ana harita)
    ├── UI/
    │   └── WBP_HUD              (Nokta crosshair, sağ üst Çatlak Çerçevesi + Dairesel Zaman Tozu Halkası, etkileşim ipucu, Narrator altyazı)
    └── Audio/
        └── (Katman bazlı ambiyans, Tik-Tak / kalp atışı, alarm, geçiş SFX, Narrator telsiz sesleri)
```

## 6. Fazlar ve Yol Haritası

1. **Faz 0 — Hızlı Kilit (Tamamlandı):** Proje adı (`Dust in Time` / `DustInTime`), UE 5.6 Saf Blueprint kararı, Zaman Makinesi + Narrator hikayesi ve `L1 → Patlama → L3 → L2 → L1` çatısı kilitlendi.
2. **Faz 1 — Altyapı & Repo + Harita İskeleti (Tamamlandı):** UE 5.6 projesi, GitHub (`KurdoJotaro/DustInTime`), `abdii` branch'i, `L_MainPersistent` ve 3 katman izolasyonu (`0 / 100000 / 200000`, SkySphere, `PostProcessVolume`) kuruldu.
3. **Faz 2 — Asset Ayıklama, `PH_...` Yer Tutucuları & PR #1 (Tamamlandı):** 7 paket temizlenip `Migrate` edildi (`Max Texture Size = 1024`), `PH_...` yer tutucuları eklendi ve **`PR #1` (`32e89ae`) ile `main`'e merge edildi**.
4. **Faz 4 — Rojo Mekanik Dikey Dilim (Kısmen Tamamlandı, Şu An Aktif):**
   * `Rojo` *(güncel `main` üzerinden `rojo` branch'ini açıp doğrudan `L_MainPersistent.umap` ve `PH_...` aktörleriyle devam eder)*: `MasterTimer` (`20/60/120 sn`, `PlayRate 1.0 / 0.333 / 0.166`), `L1 → Patlama → L3 → L2 → L1` geçişi + `BP_EarlyExitTrigger`, `BP_SkyRift` (`512x512` RT + `24 FPS` Timer + `PH_Cam_L1 → PH_SkyRift_L2`, `PH_Cam_L2 → PH_SkyRift_L3`), şablon `BP_FirstPersonCharacter` temelli `BP_DustCharacter` (`Shift` koşma + nokta crosshair + `Sol Tık (LMB)` etkileşim / `BPI_Interactable`), `BP_TimeMachine` ve `WBP_HUD` (Dairesel Zaman Tozu Halkası + altyazı) sistemlerini `rojo → main` PR ile tamamlar.
5. **Faz 3 — Abdii Ortam Kurulumu, Bulmaca & `Level Sequence` (Rojo Sonrası Sıradaki):**
   * `Abdii`: Rojo mekanikleri `main`'e geldikten sonra 3 geniş ortamı görsel olarak detaylandırır, `Level Sequence` sahnelemelerini kurar, bulmaca adımını ve Narrator repliklerini netleştirip `abdii → main` PR açar.
