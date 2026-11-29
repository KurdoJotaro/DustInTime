# Dust in Time — MVP devir panosu

**Kararlı main tabanı `a8a4807` (PR #5) · L2 teslim dalı `rojo` (`6d3a87f`) · Unreal Engine 5.6**

48 saatlik jam'in önceliği baştan sona oynanabilen, kazanılabilen ve Windows için paketlenebilen birinci şahıs zaman döngüsü oyunu. Oyuncu, üç katmanda bir deneyin izlerini takip ederek L1'deki zaman makinesinin patlamasını önler.

Blueprint değişikliklerini kullanıcı Unreal Editor arayüzünden yapar. Python ile Blueprint üretme veya graph, node, pin düzenleme, Unreal MCP köprüsü, özel C++ modülü ve deneysel otomasyon kullanılmaz. Editör otomasyonu açık kullanıcı onayı gerektirir. `.uasset` ve `.umap` dosyaları doğrudan düzenlenmez.

## Kararlı tabanda bulunan sistemler

| Merge | Teslim edilen kapsam |
| --- | --- |
| PR #1 · `32e89ae` | `L_MainPersistent` sahne iskeleti, üç katman, yer tutucular ve yedi aktarılmış asset paketi. |
| PR #3 · `2a83e38` | `GI_LoopState`, `GM_TimeLoop`, FPS karakteri ve controller, sprint, raycast etkileşimi ve erken çıkış portalları. |
| PR #4 · `c878719` | `WBP_HUD`, patlama efektleri, `BPI_LoopResettable`, `BP_TimeMachine` ve zafer ekranı. |

| PR #5 · `a8a4807` | Minimal 3+3+2 bulmaca sistemi, katmanlar arası ilerleme, patlamada reset, gerçek kazanma koşulu ve başarısız makine etkileşiminde süre cezası. |

PR #5 main tabanına entegre edildi. L2 ortam çalışması `rojo` dalında tamamlandı; main entegrasyonu için PR bekliyor. Oynanış ve regresyon testlerinin durumu kullanıcı bildirimine dayanır.

## MVP oynanış durumu — 29 Kasım 2026

**Tamamlandı ve kullanıcı tarafından test edildi.** Minimal bulmaca sistemi kuruldu. `L_MainPersistent` içinde L3'e **3 enerji düğümü**, L2'ye **3 vana** ve L1'e **2 güç kesici** yerleştirildi. İlerleme katman geçişlerinde korunuyor. L1 patlaması, L3'e geçmeden önce sayaçları ve bulmaca nesnelerinin tamamlanma durumunu sıfırlıyor.

`BP_TimeMachine` gerçek kazanma koşuluna bağlı. **3+3+2** tamamlandığında geçerli makine etkileşimi zaferi tetikliyor. Başarısız makine etkileşiminde kalan süre **10 saniye veya üzerindeyse 10 saniye** düşülüyor. Kalan süre **10 saniyenin altındaysa** ceza uygulanmıyor.

### L2 endüstriyel ortam — tamamlandı

Rojo, `Factory_LP` paketinden fabrika yapıları, tanklar, borular ve yolları yerleştirdi; lokal aydınlatma, spawn, üç vana istasyonu ve çıkış portalı düzenlendi. Mevcut `BP_PuzzleNode` instance’larının `NodeMesh`, `InteractCollision` ve tamamlanma göstergesi üzerinden görsel ve etkileşim düzenlemeleri yapıldı. Ortak bulmaca Blueprint mantığı değiştirilmedi.

- `d3ca644`: L2 ortam tasarımı.
- `6d3a87f`: İlgisiz Config, yol mesh’i ve ortak gökyüzü materyali değişikliklerinin geri alınması. Kararlı tabana göre net fark yalnızca `L_MainPersistent.umap` dosyasıdır (dokümantasyon güncellemesi öncesinde).
- Tam döngü, üç vana, katman geçişleri ve Victory HUD kullanıcı tarafından başarıyla test edildi. İlgisiz değişiklikler geri alındıktan sonraki regresyon testi de başarılı. Platform sınırları ve bonus süresiz L1 rotası için ayrı test sonucu bildirilmedi.

### Korunacak oyun akışı

- `L1 → Patlama → L3 → L2 → L1`. Temel süreler L1'de **20 sn**, L2'de **60 sn**, L3'te **120 sn**.
- Sol tık raycast etkileşimi ve Shift sprint korunur. Erken çıkış portalları L3 → L2 ve L2 → L1 yönlerinde çalışır. Bonuslar sırasıyla kalan sürenin **1/2** ve **1/3**'ü, otomatik geçişlerde sıfırdır. Portalı erken kullanmak, eksik bulmacayı tamamlanmış saymaz.
- Bulmaca ilerlemesi **3 enerji düğümü → 3 vana → 2 kesici → makineyi kullan**. Sayaçlar ve tamamlanma işaretleri L3 → L2 → L1 boyunca taşınır. L1 patladığında, L3'e dönmeden önce sıfırlanır.
- **SkyRift iptal edildi.** `PH_SkyRift_*` ve `PH_Cam_*` eski tasarımın izleridir. Erken çıkış portalları mevcut MVP kapsamındadır. `rojo_gorev_checklist.html` önceki sprintin tarihsel rehberidir.

### Tek harita ve paylaşım

| Outliner bölgesi | Referans koordinatı | Spawn etiketi | Mevcut katman içeriği |
| --- | --- | --- | --- |
| `Layer1_Real` | `(0, 0, 0)` | `Spawn_L1` | `SciFi_BioLaboratory`, `LED_Generator`, `M_Sky_L1` |
| `Layer2_Mid` | `(0, 100000, 0)` | `Spawn_L2` | `Factory_LP` — ortam ve üç vana istasyonu tamamlandı |
| `Layer3_Deep` | `(0, 200000, 0)` | `Spawn_L3` | `Env_SciFi` |

Ortak görseller `SharedArt/AbsorbtionFX`, `SharedArt/AdvancedPortalsSystemVFX` ve `SharedArt/Chaotic_Skies` altında. Katmanlar `L_MainPersistent` içinde kalır. Yerleşimde gerçek PlayerStart ve portal konumları Editor'den kontrol edilir. Lokal ışık ve Post Process sınırları korunur.

Rojo L2 ortamını tamamladı; sıradaki görevi L1 laboratuvar ortamıdır. L3 ortam tasarımı Abdii’ye ayrıldı. Bu MVP turundaki bulmaca Blueprint değişiklikleri `abdii` üzerinde Editor’de elle uygulandı. Ortak harita, Config ve aynı binary asset üzerinde paralel düzenleme yapılmaz. Haritayı devralacak kişi önce önceki çalışmanın PR ile main’e alınmasını ve kendi dalının güncellenmesini sağlar. L1 ve L3 farklı katmanlar olsa da aynı `.umap` dosyasında bulunur. Takımın normal entegrasyon yolu kişi dalından `main`e PR’dır.

## MVP iş sırası

1. **Tamamlandı — oynanış ve bulmaca yerleşimi.** 3+3+2 akışı, patlama reseti, zafer ve süre cezası kullanıcı tarafından test edildi.
2. **Tamamlandı — L2 minimal endüstriyel ortam.** Oynanış ve regresyon testi başarılı; PR ile main entegrasyonu bekliyor.
3. **Sıradaki — L1 laboratuvar ortamı (Rojo).** İki güç kesici ve zaman makinesi kolayca bulunabilsin. Etkileşim raycast’ini ve bonus süre olmadan 20 saniyeye sığan rotayı koru.
4. **Bekliyor — L3 ortam tasarımı (Abdii).** Üç enerji düğümü ve portal erişilebilir olsun. Ortak harita düzenlemesini sırayla yap.
5. **Bekliyor — Windows paketleme.** Ortam düzenlemesinden sonra PIE’da rotayı yeniden dene. Windows paketi al, exe’yi editör dışında aç ve başlangıçtan zafer ekranına kadar oyna.
6. **Bekliyor — ses entegrasyonu.** Ses ihtiyaç listesi hazırlandı; indirme ve Blueprint bağlantıları henüz yapılmadı. Katman ambiyansları, bulmaca, makine, portal, süre uyarısı ve zafer sesleri önceliklidir. Ses toplama paralel yürütülebilir; entegrasyon ilk çalışan Windows paketini geciktirmemelidir.

Dejavu, DataTable, Sequencer, özel seslendirme ve ana menü bu aşamanın dışında. Ortam sanatı ve deneyim iyileştirmeleri, çalışan paket alındıktan sonra değerlendirilecek.

## Arşiv — toplu manuel Blueprint uygulama rehberi

Bu bölüm, tamamlanan bulmaca sistemi için hazırlanan ilk kurulum tarifini referans olarak saklar. Güncel davranış, süre cezası ve iş sırası için yukarıdaki MVP durumunu esas al.

### 1. GM_TimeLoop — sayaçlar ve kabul kapısı

My Blueprint → Variables altında `L3_NodesDone`, `L2_ValvesDone`, `L1_BreakersDone` değişkenlerini **Integer**, varsayılan **0** olarak ekle. Bunları instance editable yapma.

My Blueprint → Functions altında `TryCompletePuzzleNode` ekle. **Pure kapalı**. Girdi `NodeLayer: Integer`, çıktı `Success: Boolean`.

1. Function Entry'den bir `Branch`e git. Condition girişine boolean `AND` ile şu koşulları bağla:
   - Mevcut `bIsTransitioning` **False**.
   - Mevcut `bIsMachineStabilized` **False**.
   - Mevcut aktif geri sayım kontrolü **True**. `TriggerVictory` bu kontrolü `MasterTimer` handle'ıyla yapıyorsa aynı `Is Timer Active by Handle` kontrolünü kullan.
   - `LayerEndTime - Get Game Time in Seconds > 0`. `UpdateTimer`ın kullandığı zaman kaynağını eşleştir. Tıklama ile timer tick'i arasındaki aralıkta süresi bitmiş bir etkileşimi kabul etmemek için kalan süreyi o anda hesapla.
   - `NodeLayer == CurrentLayer`. `CurrentLayer` ve kazanma bayrağını mevcut GI veya GM getter'ından al. Mevcut GI erişimi cast gerektiriyorsa `Cast Failed` yolundan `Success=False` dön.
2. False çıkışı → `Return Node` (`Success=False`). True çıkışı → `Switch on Int` (`Selection=NodeLayer`, pinler **1, 2, 3**). Default → False.
3. Her pin aşağıdaki koşulu bir `Branch`te kontrol etsin. True yolunda yalnız ilgili Integer sayacı `Get → + 1 → Set` ile artır ve **Set exec çıkışından** `Success=True` dön. False yolunda `Success=False` dön.

| Switch pini | Kabul koşulu | Artırılan sayaç |
| --- | --- | --- |
| 3 | `L3_NodesDone < 3` | `L3_NodesDone` |
| 2 | `L3_NodesDone == 3 AND L2_ValvesDone < 3` | `L2_ValvesDone` |
| 1 | `L3_NodesDone == 3 AND L2_ValvesDone == 3 AND L1_BreakersDone < 2` | `L1_BreakersDone` |

`CanStabilizeMachine` adında **Pure** bir fonksiyon ekle. Tek çıkış `CanStabilize: Boolean`. Return pinine üç `Equal (Integer)` karşılaştırmasını AND ile bağla:

```text
L3_NodesDone == 3 AND L2_ValvesDone == 3 AND L1_BreakersDone == 2
```

Bu fonksiyon bulmaca durumunu okur. Makinenin tıklanabildiği zaman ve katman aşağıdaki etkileşim kapısında kontrol edilir.

### 2. BP_PuzzleNode — ortak etkileşimli aktör

`Content/_Game/Systems` altında **Actor Blueprint** oluştur. Class Settings → Implemented Interfaces kısmına mevcut `BPI_Interactable` ve `BPI_LoopResettable` ekle. Compile sonrası interface üyelerini My Blueprint → Interfaces bölümünden aç.

| Ad | Tip | Ayar |
| --- | --- | --- |
| `NodeLayer` | Integer | Instance Editable. Haritada 3, 2 veya 1 ver. |
| `bCompleted` | Boolean | Varsayılan False. Bu aktörün tamamlanma durumu. |
| `PromptText` | Text | Instance Editable. Hedefe göre kısa eylem metni. |
| `StaticMesh` | Static Mesh Component | Görünür mesh. Etkileşim trace'i için Visibility kanalını Block yap. |
| `CompletedMarker` | Text Render Component | Örneğin yeşil `TAMAM` metni. Oyunda başlangıçta gizli, collision kapalı. |

Mesh'in kullanılabilir collision'ı yoksa küçük bir Box Collision ekle ve yalnız bu kutunun Visibility raycast'ini karşılamasını sağla. Oyuncu hareketini engellemek gerekmiyorsa Pawn yanıtını Ignore bırak. PIE'da crosshair'in hedefi yakaladığını kontrol et.

- **`Interact(Interactor: Actor)`:** `Branch(bCompleted)`. True yolunu bitir. False → `Get Game Mode` Return Value → `Cast To GM_TimeLoop` Object girişi. Cast başarı exec → `TryCompletePuzzleNode` (Target = cast çıktısı, `NodeLayer` = instance değişkeni) → `Branch(Success)`. True → `Set bCompleted=True` → `CompletedMarker: Set Hidden in Game(False)`. False ve Cast Failed yollarını bitir. Böylece aynı aktörün tekrar tıklanması GM sayacını artırmaz.
- **`GetInteractPrompt`:** `Select Text` ile `bCompleted` true iken `Tamamlandı`, false iken instance `PromptText` döndür. HUD mevcut interface üzerinden metni alır.
- **`Event ResetForNewLoop`:** `Set bCompleted=False` → `CompletedMarker: Set Hidden in Game(True)`. Aktör ve mesh kalır, etkileşim tekrar açılır.

### 3. GM_TimeLoop — reseti patlama yoluna taşı

1. `ResetWorldState` içinde, mevcut `ResetForNewLoop` interface dağıtımından **önce** üç Integer'ı sırasıyla **0** yap. Mevcut aktör listesinin sahnedeki `BPI_LoopResettable` uygulayıcılarını kapsadığını doğrula. Liste sabitse yeni düğümleri dahil et. Mevcut dağıtım yolunu bir kez çalıştır.
2. `CompleteLayerTransition` içindeki **`ResetWorldState` çağrısını** çıkar. Çağrının exec öncesini ve sonrasını aynı dalda yeniden bağla. `LoopCount`, teleport, sayaç başlatma ve bonus bağlantılarını koru.
3. `TriggerExplosion` içinde, mevcut patlama efektleri ve gecikme zincirinde **L3 geçişini başlatan exec yolunu** takip et. Geçiş kilidi devredeyken, L3 teleport/geçiş çağrısından hemen önce `ResetWorldState` ekle. Reset ilk patlamada ve sonraki her L1 patlamasında bir kez çalışmalı. L3 başlangıcındaki bonus **0** kalmalı.

### 4. BP_TimeMachine — gerçek kazanma

`BP_TimeMachine` içindeki mevcut `Interact` implementasyonunu aç ve `TriggerVictory`ye giden exec yolunu bul. GM referansını mevcut cast'ten al. Geçerli GM/GI, **L1**, **geçiş yok**, **henüz kazanılmadı**, **geri sayım aktif** ve **anlık kalan süre > 0** şartlarını, GM tarafındaki mevcut `TriggerVictory` kontrolleriyle eşleştir. Bu kontroller zaten `TriggerVictory` içinde eksiksizse orada koru. Eksikse, state'in sahibi olan GM'de bu kontrolleri tamamla.

Mevcut çağrıdan önce `Branch(CanStabilizeMachine())` ekle. True exec → mevcut `TriggerVictory` (Target = GM referansı). False exec → mevcut HUD geri bildirim yolu varsa kısa **“3 düğüm, 3 vana ve 2 kesiciyi tamamla”** mesajı ver veya makinenin mevcut `GetInteractPrompt` çıktısında aynı hedefi göster. Zafer yolunda var olan timer durdurma, durum bayrağı ve zafer ekranını `TriggerVictory` yönetir.

GM ve makinede `Find References` ile `TriggerVictory` çağrılarını kontrol et. Oyuncunun erişebildiği debug zafer yolu varsa aynı bulmaca kapısından geçir veya MVP'de devre dışı bırak.

### 5. Haritaya yerleştir, test et ve paketle

`L_MainPersistent` içinde mevcut spawn ve portal yerleşimlerini koru. L3'e **3** enerji düğümü, L2'ye **3** vana, L1'e makineye yakın **2** kesici yerleştir. `NodeLayer` ve `PromptText` değerlerini instance Details'ta ata. Örnek promptlar `Enerji düğümünü etkinleştir`, `Vanayı aç`, `Kesiciyi devreye al`. Mevcut `BP_TimeMachine` instance'ını kullan. İlk turda L1 kesicilerinin önkoşullar nedeniyle kilitli olması beklenir. L1 dönüşünde iki kesici ve makineye bonus süre olmadan da erişilebilmeli.

| Test | Beklenen sonuç |
| --- | --- |
| Aynı düğüme iki kez tıkla, yanlış katmanı dene | Aynı aktör yalnız bir kez sayılır. Yanlış katmanda sayaç ve görsel durum değişmez. |
| L3 tamamlanmadan L2'ye, L2 tamamlanmadan L1'e çık | Portallar ve bonuslar çalışır. Vana veya kesici kabul edilmez. Makine zafer vermemeli. |
| 3 düğüm → 3 vana → 2 kesici → makine | İlerleme katmanlar arasında korunur. Makine zafer ekranını açar, geri sayım durur. |
| Bulmaca eksikken makineye tıkla | Kalan süre 10 saniye veya üzerindeyse 10 saniye düşer. Kalan süre 10 saniyenin altındaysa süre cezası uygulanmaz. |
| Geçiş, süre sonu ve zaferden sonra tıklama | Yeni bulmaca ilerlemesi yazılmaz. |
| Kısmi ilerlemeden sonra L1'de süreyi bitir | Patlamayla üç sayaç ve aktör işaretleri sıfırlanır. L3'te yeniden başlanabilir. |
| Zamanlayıcı, portal ve HUD | Normal geçiş bonus vermez. Örneğin L3'te 80 sn kalmışken erken çıkış L2'ye 40 sn bonus ekler. Sayaç ve etkileşim promptu görünür. |

Değiştirdiğin Blueprint'leri Compile et ve Editor'den kaydet. PIE sonrasında Windows paketi al. Paketlenen exe'yi editör dışında aç. Başlangıç haritasının `L_MainPersistent` olduğunu, giriş ve portalların çalıştığını, tam rotanın zafer ekranına ulaştığını kontrol et.

## Mesh adayları

Aşağıdakiler diskteki `.uasset` yollarından türetilen Unreal paket yollarıdır. Aday seçimi dosya adlarına dayanıyor. Boyut, görünüm, pivot ve collision'ı Content Browser önizlemesinde değerlendir. Vana ve kesici adayları MVP için temsilî parçalardır.

| Rol | Asset paket yolu |
| --- | --- |
| Enerji düğümü | `/Game/_Game/Layers/Layer3_Deep/Art/Env_SciFi/Meshes/BasicShapes/SM_Sphere` |
| Enerji düğümü | `/Game/_Game/Layers/Layer3_Deep/Art/Env_SciFi/Meshes/BasicShapes/SM_CirclePlane_Flat` |
| Vana | `/Game/_Game/Layers/Layer2_Mid/Art/Factory_LP/Meshes/SM_Factory_Tank_Joint_Pipe` |
| Vana | `/Game/_Game/Layers/Layer2_Mid/Art/Factory_LP/Meshes/SM_Factory_Small_pipe_Corner` |
| Güç kesici | `/Game/_Game/Layers/Layer1_Real/Art/SciFi_BioLaboratory/StaticMeshes/Interior/SM_Electrical_Shelf_01` |
| Güç kesici | `/Game/_Game/Layers/Layer1_Real/Art/SciFi_BioLaboratory/StaticMeshes/Misc/Cables/SM_Cable_Socket` |
| Zaman makinesi | `/Game/_Game/Layers/Layer1_Real/Art/SciFi_BioLaboratory/StaticMeshes/Interior/SM_Plant_Grower_Capsule` |
| Zaman makinesi | `/Game/_Game/Layers/Layer1_Real/Art/SciFi_BioLaboratory/StaticMeshes/Interior/SM_Water_Tank` |
