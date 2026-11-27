# Dust in Time — Tasarım, Kurulum ve Mimari Özeti

> **Durum (Faz 0 Tamamlandı, Faz 1 Altyapısı Hazır):**
> Bu doküman 48 saatlik Game Jam kapsamında **Dust in Time** (`DustInTime`) projesi için Faz 0 kararlarını kilitleyen ve Faz 1–3 üretimini yönlendiren ana referans belgesidir.

## 1. Proje Özeti ve Kısıtlar

* **Oyun Adı:** **Dust in Time** *(Teknik / Repo / `.uproject` Adı: `DustInTime`)*
* **Tema:** "Zaman Kısıtlı"
* **Motor & Altyapı:** Unreal Engine **5.6** · **Saf Blueprint** · **First Person Template** *(ek MCP/Python eklentisi kullanılmayacak)*
* **Toplam Süre:** 48 saat *(kapsam acımasızca dar tutulmalı)*
* **Ekip:** 2 kişi (**Abdii** ve **Rojo**)
* **Sürüm Kontrolü:** GitHub (proje kökündeki [proje-yöneticisi.bat](file:///c:/zzzzz/Random/KOD/IucSandboxGamejam/proje-yöneticisi.bat) ve [.gitignore](file:///c:/zzzzz/Random/KOD/IucSandboxGamejam/.gitignore) ile)
* **Asset Stratejisi:** Hazır 3D ortam/asset paketleri + gerektiğinde harici araçlarla üretilip içeri alınacak statik modeller, dokular ve sesler.

## 2. Kesinleşmiş Kararlar (Locked Decisions)

### 2.1. Tür, Kamera ve Sanat Yönü

* **Kamera:** First-Person (**FPS**), 3D.
* **Rig/Animasyon Kısıtı:** 48 saatlik kapsamda zaman kaybı ve kalite riski yaratmamak için sahnede rig'li/animasyonlu 3D insan karakter kullanılmayacak.
* **Katman Bazlı Sanat Stili:** 3 katman, **farklı sanat stillerine sahip hazır 3D ortamlardan** oluşacak. Gerçeklikten uzaklaştıkça dünyanın stilize/soyutlaşması bilinçli bir görsel anlatım aracı olarak kullanılacak.

### 2.2. Çekirdek Oyun Akışı (Core Loop)

* **3 Katmanlı Yapı:**
  * **Katman 1 (Gerçek Dünya):** Çok kısa sürede patlayacak, şifre/çözüm gerektiren bir **bomba** bulunur.
  * **Katman 2 (Orta Katman):** Katman 1'e göre zamanın daha yavaş aktığı ara katman.
  * **Katman 3 (En Derin Katman):** Zamanın en yavaş aktığı, oyuncuya en uzun inceleme/çözüm süresini veren katman.
* **Zorunlu Akış Yönü (`İlk Ölüm → 3 → 2 → 1`):**
  1. **Açılış (Sadece İlk Tur):** Oyuncu Katman 1'de başlar, birkaç saniye içinde ne yapacağını bilemeden bomba patlar.
  2. **Döngü Başlangıcı:** Patlama anındaki uzay-zaman çatlağı bilinci **Katman 3'e** fırlatır.
  3. **Otomatik Yükselme:** Zaman akışına bağlı olarak çatlak kapandıkça oyuncu otomatik olarak sırasıyla **Katman 3 → Katman 2 → Katman 1** yönünde yukarı çekilir. Oyuncu keyfi olarak alt katmana inemez.
  4. **Erken Yukarı Çıkış Kuralı:** Önceki döngülerde bir katmanı zaten çözmüş olan oyuncunun boşa beklememesi için her alt katmanda tek yönlü bir **"erken yukarı çık"** tetikleyicisi bulunur. Harcanmayan gerçek saniyeler üst katmanlara (özellikle Katman 1'deki bomba süresine) ek süre olarak kalır.

### 2.3. Zaman Matematiği ve Sıfırlanma Kuralı

* **Ortak Akan Sayaç (Seçenek A):** Tüm katmanlar Katman 1'deki bombanın tek bir merkezi geri sayımını paylaşır. Her alt katmanda bu merkezi sürenin akışı farklı çarpanlarla yavaşlar (Katman 3'te en yavaş/en uzun, Katman 2'de orta, Katman 1'de 1:1 gerçek zamanlı).
* **Tam Sıfırlanma + Bilgi Taşıma:** Süre dolup bomba patladığında dünyadaki her şey tamamen başa sarar. İlerleme fiziksel envanter veya kalıcı kapı açma ile değil, **oyuncunun öğrendiği bilgiyle** (Outer Wilds / Twelve Minutes mantığı) taşınır. Oyuncu çözümü öğrendiğinde alt katmanları hızla geçip Katman 1'deki bombayı durdurabilir.

### 2.4. Üst Katman Gözlem Mekanizması

* Her alt katmanda **sadece bir üst katmanı** gösteren bir kamera/monitör ekranı bulunur (Katman 3 → Katman 2'yi; Katman 2 → Katman 1'i izler).
* Oyuncu aynı anda sadece tek bir katman geçişinin yavaşlatma oranını canlı görür.
* **Teknik Yaklaşım:** `Global Time Dilation` kullanılmayacak. Her katmanda oyuncudan bağımsız çalışan otomatik bir olay **Level Sequence** olarak kurulacak; bir alt katmandan izlenirken bu Sequence'in oynatma hızı (`Play Rate`) düşürülecek.

### 2.5. Hikaye ve Sunum (Şimdilik Kilitli)

* **Hikaye Kancası:** Bomba yalnızca oyuncuyu değil, ses/telsiz üzerinden iletişim kurulan **sevdiğimiz birini / telsiz operatörünü** de tehdit eder.
* **Anlatım Sunumu:** İlk ölümün ardından uzay-zaman çatlağı ve döngü mantığı, **ses + altyazı** desteğiyle oyuncuya kısa ve net biçimde aktarılır *(geliştirme sırasında gerekirse revize edilebilir)*.

## 3. Esnek Bırakılan Tasarım Başlıkları ve Dikey Dilim Varsayılanları

Aşağıdaki 3 başlık şimdilik esnek bırakılmıştır; Faz 2 (Dikey Dilim) bloke olmasın diye kolayca değiştirilebilir geçici varsayılanlarla başlanacaktır:

1. **İç Mekanik ve Bulmaca Zinciri (`3 → 2 → 1`):**
   * *Geçici Varsayılan:* Çekirdek `BPI_Interactable` (`E` tuşu) + **Şablon 1 (Sinyal & Devre Odaklı)** — monitörden üst katmandaki hızlı mekanizmayı yavaş çekimde okuyup kod/sıralama/kablo çözme.
   * *Esneklik:* `BP_PlayerFPS` ve `BPI_Interactable` mimarisi gerekirse tek obje taşıma veya zamanlı kapı mekaniği eklemeye açık tutulur.
2. **Bilgi Takibi (Hafıza vs. Minimal HUD):**
   * *Geçici Varsayılan:* Kısa 3–4 haneli kodlarla **saf hafıza** uyumlu tasarım; `WBP_HUD` içinde gerekirse sonradan açılıp kapatılabilecek opsiyonel not/ipucu alanı.
3. **Kesin Süre ve Yavaşlama Oranları:**
   * *Geçici Varsayılan:* **15 sn (Katman 1, 1x) / 45 sn (Katman 2, 3x yavaş) / 90 sn (Katman 3, 6x yavaş)**.
   * *Esneklik:* Tüm süre ve hız çarpanları `GM_TimeLoop` üzerinde dışa açık değişkenler olarak tutulur; playtest sonrası anında ayarlanabilir.

## 4. Ekip Görev Dağılımı ve Git İş Akışı

| Rol | Sorumlu Üye | Sorumluluk Alanları |
| :--- | :--- | :--- |
| **Tasarım, Sanat & Ses** | **Abdii** | Fikir ve genel yapı, bölüm tasarımı (Level Design), 3 farklı ortamın kurulumu, görsel/materyal düzeni, Level Sequence sahnelemeleri, animasyon, ses tasarımı, asset üretimi/entegrasyonu. |
| **Mekanik & Altyapı** | **Rojo** | Merkezi zamanlayıcı (`MasterTimer`), katman geçiş sistemi (`3 → 2 → 1` + erken çıkış), `Level Sequence` `Play Rate` senkronizasyonu, `SceneCapture2D` monitör sistemi, etkileşim mekanikleri, UI/HUD, paketleme. |

### Git Çakışmasız Çalışma Kuralları

* **Abdii** ve **Rojo** aynı anda aynı dosya üzerinde çalışmayacak.
* Unreal'ın `.uasset` ve `.umap` dosyaları binary olduğu için `git merge` ile birleştirilemez. Bu yüzden:
  * Mekanik mantığı `ActorComponent` veya ayrı Blueprint sınıflarında tutulmalı.
  * Görsel ortamlar ve mekanik aktörleri farklı **Sublevel**'lara veya net klasörlere ayrılmalı (`L1_Art`, `L1_Gameplay` vb.).

## 5. Kurulum ve Teknik Kısıtlar

### 5.1. Repo ve Proje Başlangıç Kurulumu

1. **Unreal Engine 5.6 Projesi:** `DustInTime` adıyla UE 5.6 **First Person (Blueprint)** projesi açılır (Starter Content ve Raytracing kapalı).
2. **`.gitignore`:** `Saved/`, `Intermediate/`, `DerivedDataCache/`, `Binaries/`, `Build/`, `.vs/`, `*.sln`, `ue_path.local.txt` hariç tutulur.
3. **`proje-yöneticisi.bat`:**
   * UE **5.6** yolunu iki PC'de de otomatik algılar (`UE_5_6_EDITOR`, `ue_path.local.txt` veya `C:\`–`F:\` taraması).
   * `DustInTime.uproject` dosyasını otomatik bulup `-EnableRemoteExecution` olmadan doğrudan başlatır.
   * Push öncesi 95 MB üzeri dosya uyarısı verir ve binary conflict uyarısı gösterir.

### 5.2. GitHub Boyut ve Performans Kısıtları

* **GitHub 100 MB Dosya Limiti:** Ağır Fab/Quixel paketlerini ham haliyle repoya eklemek `git push` hatasına yol açar. Sadece sahnede kullanılan mesh'ler projeye alınmalı, 4K dokular 1K–2K'ya çekilmelidir.
* **Monitör Performansı (`SceneCapture2D`):**
  * `RenderTarget` çözünürlüğü **512x512** tutulmalı.
  * Monitör materyaline CRT / scanline / parazit efekti eklenerek düşük çözünürlük stilize edilmeli.
  * Kullanılmayan katmanların `SceneCapture2D` bileşenleri `bCaptureEveryFrame = false` ile kapatılmalı (sadece oyuncunun bulunduğu katmanın izlediği üst katman kamerası aktif olmalı).

### 5.3. Hedef Unreal Engine 5.6 Proje İskeleti

```text
Content/
└── _Game/
    ├── Core/
    │   ├── GM_TimeLoop          (MasterTimer, döngü ve katman geçiş yönetimi)
    │   ├── GI_LoopState         (İlk ölüm bayrağı gibi döngüler arası minimal durum)
    │   ├── BP_PlayerFPS         (Hareket + LineTrace Etkileşim + Opsiyonel Taşıma)
    │   └── BPI_Interactable     (Ortak Etkileşim Interface'i)
    ├── Systems/
    │   ├── BP_LayerMonitor      (SceneCapture2D + RenderTarget + CRT Materyal)
    │   ├── BP_EarlyExitTrigger  (Üst katmana erken geçiş tetikleyicisi)
    │   └── BP_Bomb              (Katman 1 ana hedefi)
    ├── Layers/
    │   ├── Layer1_Real/         (Art assetleri + L1 Sequence + L1 bulmaca aktörleri)
    │   ├── Layer2_Mid/          (Art assetleri + L2 Sequence + L2 bulmaca aktörleri)
    │   └── Layer3_Deep/         (Art assetleri + L3 Sequence + L3 bulmaca aktörleri)
    ├── Maps/
    │   └── L_MainPersistent     (3 katmanı uzak koordinatlarda veya Sublevel'da tutan ana harita)
    ├── UI/
    │   └── WBP_HUD              (Minimal reticle, etkileşim ipucu, altyazı, opsiyonel sayaç/not)
    └── Audio/
        └── (Katman bazlı ambiyans, alarm, geçiş SFX, telsiz/ses filtreleri)
```

## 6. Fazlar ve Yol Haritası

1. **Faz 0 — Hızlı Kilit (Tamamlandı):** Proje adı (`Dust in Time` / `DustInTime`), UE 5.6 Saf Blueprint kararı, hikaye sunumu ve esnek varsayılanlar belirlendi.
2. **Faz 1 — Altyapı & Repo Kurulumu (Aktif):** UE 5.6 projesinin oluşturulması, GitHub bağlantısı, ilk push ve Rojo'nun repoyu çekmesi.
3. **Faz 2 — Dikey Dilim (Vertical Slice - Öncelik 1):** Sanat assetlerini beklemeden gri kutu (greybox) 3 odada şu çekirdeği çalışır hale getir:
   * `MasterTimer` ile tek merkezi geri sayım,
   * İlk ölüm → `Katman 3 → Katman 2 → Katman 1` otomatik ışınlanma/geçiş + erken çıkış tetikleyicisi,
   * Bir üst katmandaki `Level Sequence`'in `Play Rate` yavaşlatılarak monitörde (`SceneCapture2D`) canlı izlenmesi,
   * `BPI_Interactable` üzerinden temel etkileşim ve Katman 1'de bombanın durdurulması/patlaması.
4. **Faz 3 — Paralel Üretim:** Dikey dilim çalıştıktan sonra **Abdii** üç katmanın görsel ortam/ses/sequencer sahnelemelerini, **Rojo** ise kilitlenen bulmaca ve sistem mekaniklerini ayrı dosyalarda/sublevel'larda eşzamanlı ilerletsin.
