@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
cd /d "%~dp0"
title Dust in Time - Unreal Engine 5.6 Proje Yöneticisi
color 0B

:main_menu
cls
color 0B
echo ======================================================
echo       DUST IN TIME - UE 5.6 PROJE YONETİCİSİ
echo ======================================================
echo.
echo  [1] Sunucudan Çek (Pull + Merge)
echo  [2] Sunucuya At (Pull + Boyut Kontrolü + Status + Commit + Push)
echo  [3] Projeyi Aç (Pull + UE 5.6 Başlat + Kapanışta Push Sor)
echo  [4] UE 5.6 Yolunu Göster / Değiştir
echo  [Q] Çıkış
echo.
set "choice="
set /p choice="Seçiminizi yapın (1/2/3/4/Q): "

if /I "!choice!"=="1" goto scenario_1
if /I "!choice!"=="2" goto push_process
if /I "!choice!"=="3" goto scenario_3
if /I "!choice!"=="4" goto manage_ue_path
if /I "!choice!"=="Q" exit /b 0
goto main_menu

:scenario_1
call :check_git
if errorlevel 1 goto wait_menu

echo.
echo [+] Sunucudan veriler çekiliyor...
git fetch origin
if errorlevel 1 (
    color 0C
    echo [!] HATA: Sunucudan veri çekilemedi. İnternet bağlantısını ve GitHub erişimini kontrol edin.
    goto wait_menu
)
git merge origin/main
if errorlevel 1 (
    call :conflict_menu
    if errorlevel 1 goto main_menu
)

echo.
echo ------------------------------------------------------
echo [+] GÜNCEL DURUM (Git Status):
git status
echo ------------------------------------------------------
echo.

:ask_merge_push
set "merge_confirm="
set /p merge_confirm="Pull ve Merge başarıyla tamamlandı. Merge sonucu sunucuya pushlansın mı? (E/H): "
if /I "!merge_confirm!"=="H" (
    echo [+] Push işlemi iptal edildi. Sadece bilgisayarında güncellendi.
    goto wait_menu
)
if /I "!merge_confirm!" neq "E" goto ask_merge_push

echo [+] Merge bilgisi sunucuya senkronize ediliyor...
git push
if errorlevel 1 (
    color 0C
    echo [!] HATA: Push başarısız oldu.
    goto wait_menu
)
color 0A
echo [+] İşlem tamamlandı. Ana menüye dönmek için bir tuşa basın...
goto wait_menu

:scenario_3
call :find_uproject
if errorlevel 1 goto wait_menu

call :resolve_ue_path
if errorlevel 1 goto wait_menu

set "HAS_GIT_ORIGIN=0"
git rev-parse --is-inside-work-tree >nul 2>&1
if not errorlevel 1 (
    git remote get-url origin >nul 2>&1
    if not errorlevel 1 set "HAS_GIT_ORIGIN=1"
)

if "!HAS_GIT_ORIGIN!"=="1" (
    echo.
    echo [+] Sunucudan güncel değişiklikler çekiliyor...
    git fetch origin
    if errorlevel 1 (
        color 0C
        echo [!] UYARI: Sunucudan veri çekilemedi. Yine de yerel proje açılıyor...
        color 0B
    ) else (
        git merge origin/main
        if errorlevel 1 (
            call :conflict_menu
            if errorlevel 1 goto main_menu
        )
    )
) else (
    echo.
    echo [!] BİLGİ: Git veya 'origin' henüz bağlı değil; senkronizasyon atlanıp proje açılıyor.
)

echo.
echo [+] Proje : !UPROJECT_NAME!
echo [+] Motor : !UE_EDITOR!
echo [+] Unreal Engine başlatılıyor... Projeyi kapatana kadar bu pencereyi AÇIK BIRAKIN.
start /wait "" "!UE_EDITOR!" "!UPROJECT!"

if "!HAS_GIT_ORIGIN!"=="0" goto main_menu

:ask_push
echo.
set "push_choice="
set /p push_choice="Motor kapandı. Yaptığın değişiklikler sunucuya gönderilsin mi? (E/H): "
if /I "!push_choice!"=="E" goto push_process
if /I "!push_choice!"=="H" (
    echo [+] Gönderim iptal edildi. Git çıktılarını inceleyebilirsiniz.
    goto wait_menu
)
goto ask_push

:push_process
call :check_git
if errorlevel 1 goto wait_menu

echo.
echo ======================================================
echo             YEDEKLEME VE YÜKLEME İŞLEMİ
echo ======================================================
echo [+] Push öncesi sunucu kontrolleri yapılıyor...
git fetch origin
if errorlevel 1 (
    color 0C
    echo [!] HATA: Sunucuya bağlanılamadı. Push öncesi pull yapılamadı.
    goto wait_menu
)
git merge origin/main
if errorlevel 1 (
    call :conflict_menu
    if errorlevel 1 goto main_menu
)

set "HAS_CHANGES="
for /f "delims=" %%I in ('git status --porcelain') do set "HAS_CHANGES=1"
if not defined HAS_CHANGES (
    color 0A
    echo.
    echo [+] Gönderilecek yeni değişiklik yok. Çalışma ağacı temiz.
    goto wait_menu
)

call :check_large_files
if errorlevel 1 goto wait_menu

echo.
echo ------------------------------------------------------
echo [+] GÖNDERİLECEK DOSYALAR (Git Status):
git status
echo ------------------------------------------------------
echo.

:ask_status_confirm
set "status_confirm="
set /p status_confirm="Yukarıdaki değişiklikleri paketleyip (commit) sunucuya göndermeyi onaylıyor musun? (E/H): "
if /I "!status_confirm!"=="H" (
    echo [+] İşlem iptal edildi. Hiçbir dosya gönderilmedi.
    goto wait_menu
)
if /I "!status_confirm!" neq "E" goto ask_status_confirm

git add .
set "commit_msg="
set /p commit_msg="Değişiklikleri anlat (Boş bırakırsan tarih/saat yazılır): "
if "!commit_msg!"=="" set "commit_msg=Güncelleme %date% %time%"
git commit -m "!commit_msg!"
if errorlevel 1 (
    color 0C
    echo [!] HATA: Commit oluşturulamadı.
    goto wait_menu
)

:push_retry
echo [+] GitHub'a gönderiliyor...
git push
if errorlevel 1 (
    color 0C
    echo.
    echo !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    echo     HATA: Dosyalar gönderilemedi. Bağlantıyı kontrol edin.
    echo !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    set "retry="
    set /p retry="Tekrar denemek ister misin? (E/H): "
    if /I "!retry!"=="E" (
        color 0B
        goto push_retry
    ) else (
        echo [+] İşlem iptal edildi.
        goto wait_menu
    )
) else (
    color 0A
    echo.
    echo [BAŞARILI] Her şey buluta gönderildi!
    goto wait_menu
)

:manage_ue_path
cls
echo ======================================================
echo             UE 5.6 MOTOR YOLU AYARLARI
echo ======================================================
echo.
call :detect_ue_silent
if defined UE_EDITOR (
    echo [+] Algılanan UE 5.6 Yolu:
    echo     !UE_EDITOR!
) else (
    echo [!] Şu anda geçerli bir UE 5.6 yolu bulunamadı.
)
echo.
echo  [1] Yeni UE 5.6 yolu gir ve ue_path.local.txt dosyasına kaydet
echo  [2] Kayıtlı yerel yolu sil (otomatik algılamaya dön)
echo  [Q] Ana menüye dön
echo.
set "ue_menu_choice="
set /p ue_menu_choice="Seçiminiz (1/2/Q): "
if /I "!ue_menu_choice!"=="1" (
    call :prompt_ue_path
    goto wait_menu
)
if /I "!ue_menu_choice!"=="2" (
    if exist "%CD%\ue_path.local.txt" del /f /q "%CD%\ue_path.local.txt"
    echo [+] ue_path.local.txt temizlendi.
    goto wait_menu
)
if /I "!ue_menu_choice!"=="Q" goto main_menu
goto manage_ue_path

:find_uproject
set "UPROJECT="
set "UPROJECT_NAME="
if exist "%CD%\DustInTime.uproject" (
    set "UPROJECT=%CD%\DustInTime.uproject"
    set "UPROJECT_NAME=DustInTime.uproject"
    exit /b 0
)
for %%F in ("%CD%\*.uproject") do (
    set "UPROJECT=%%~fF"
    set "UPROJECT_NAME=%%~nxF"
    exit /b 0
)
color 0C
echo.
echo [!] HATA: Bu klasörde DustInTime.uproject veya başka bir .uproject dosyası bulunamadı!
echo     Beklenen konum: %CD%
echo     Önce UE 5.6 projesini bu klasöre oluşturun veya dosyaları buraya taşıyın.
exit /b 1

:resolve_ue_path
call :detect_ue_silent
if defined UE_EDITOR exit /b 0
echo.
echo [!] UE 5.6 (UnrealEditor.exe) otomatik olarak bulunamadı.
call :prompt_ue_path
exit /b %errorlevel%

:detect_ue_silent
set "UE_EDITOR="
if defined UE_5_6_EDITOR (
    call :validate_ue_candidate "%UE_5_6_EDITOR%"
    if not errorlevel 1 exit /b 0
)
if exist "%CD%\ue_path.local.txt" (
    for /f "usebackq delims=" %%L in ("%CD%\ue_path.local.txt") do (
        if not "%%L"=="" (
            call :validate_ue_candidate "%%L"
            if not errorlevel 1 exit /b 0
        )
    )
)
for %%D in (C D E F) do (
    for %%P in (
        "%%D:\Program Files\Epic Games\UE_5.6\Engine\Binaries\Win64\UnrealEditor.exe"
        "%%D:\Epic Games\UE_5.6\Engine\Binaries\Win64\UnrealEditor.exe"
        "%%D:\UE_5.6\Engine\Binaries\Win64\UnrealEditor.exe"
    ) do (
        if exist %%P (
            set "UE_EDITOR=%%~P"
            exit /b 0
        )
    )
)
exit /b 1

:prompt_ue_path
echo.
echo Örnek: C:\Program Files\Epic Games\UE_5.6
echo (İsterseniz doğrudan UnrealEditor.exe tam yolunu da yazabilirsiniz. İptal için Q yazın.)
set "user_ue_path="
set /p user_ue_path="UE 5.6 kurulum klasörünü veya exe yolunu girin: "
if /I "!user_ue_path!"=="Q" exit /b 1
if "!user_ue_path!"=="" goto prompt_ue_path

call :validate_ue_candidate "!user_ue_path!"
if errorlevel 1 (
    color 0C
    echo [!] Geçersiz yol! UnrealEditor.exe bulunamadı: !user_ue_path!
    color 0B
    goto prompt_ue_path
)
> "%CD%\ue_path.local.txt" echo !UE_EDITOR!
echo [+] UE 5.6 yolu ue_path.local.txt dosyasına kaydedildi: !UE_EDITOR!
exit /b 0

:validate_ue_candidate
set "cand=%~1"
if "!cand!"=="" exit /b 1
if "!cand:~-1!"=="\" set "cand=!cand:~0,-1!"
if /I "!cand:~-16!"=="UnrealEditor.exe" (
    if exist "!cand!" (
        set "UE_EDITOR=!cand!"
        exit /b 0
    )
    exit /b 1
)
if exist "!cand!\Engine\Binaries\Win64\UnrealEditor.exe" (
    set "UE_EDITOR=!cand!\Engine\Binaries\Win64\UnrealEditor.exe"
    exit /b 0
)
exit /b 1

:check_git
git rev-parse --is-inside-work-tree >nul 2>&1
if errorlevel 1 (
    color 0C
    echo.
    echo [!] HATA: Bu klasörde henüz Git reposu başlatılmamış (.git yok).
    echo     Önce 'git init -b main' ve 'git remote add origin ^<URL^>' adımlarını tamamlayın.
    exit /b 1
)
git remote get-url origin >nul 2>&1
if errorlevel 1 (
    color 0C
    echo.
    echo [!] HATA: 'origin' adlı uzak GitHub reposu tanımlı değil.
    echo     Önce: git remote add origin ^<GitHub_Repo_URL^>
    exit /b 1
)
exit /b 0

:check_large_files
set "LARGE_FOUND="
for /f "delims=" %%F in ('powershell -NoProfile -Command "$ex=@('\.git\\','\\Saved\\','\\Intermediate\\','\\DerivedDataCache\\','\\Binaries\\'); Get-ChildItem -File -Recurse -Force | Where-Object { $p=$_.FullName; ($ex | Where-Object { $p -match $_ }).Count -eq 0 -and $_.Length -ge 99614720 } | ForEach-Object { '{0:N1} MB - {1}' -f ($_.Length/1MB), $_.FullName }"') do (
    if not defined LARGE_FOUND (
        color 0C
        echo.
        echo !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
        echo   UYARI: 95 MB ÜZERİ DOSYALAR TESPİT EDİLDİ!
        echo   GitHub 100 MB üzeri dosyaları reddeder ^(push hatası^).
        echo !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
        set "LARGE_FOUND=1"
    )
    echo   * %%F
)
if defined LARGE_FOUND (
    echo.
    set "large_confirm="
    set /p large_confirm="Buna rağmen devam etmek istiyor musun? (E/H): "
    if /I "!large_confirm!" neq "E" (
        echo [+] İşlem iptal edildi. Büyük dosyaları küçültüp veya hariç tutup tekrar deneyin.
        exit /b 1
    )
    color 0B
)
exit /b 0

:conflict_menu
color 0C
echo.
echo !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
echo   HATA: Çakışma (Merge Conflict) tespit edildi!
echo !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
echo.
echo Çakışan dosyalar:
git diff --name-only --diff-filter=U
echo.
echo [!] KRİTİK UYARI: Unreal .uasset ve .umap dosyaları binary'dir.
echo     [1] Ours veya [2] Theirs seçimi karşı tarafın işini TAMAMEN EZER.
echo     Emin değilseniz [3] İptal Et seçip ekip arkadaşınızla haberleşin.
echo.
echo Seçim yapın:
echo  [1] Benimkileri koru (Ours)
echo  [2] Sunucudakileri al (Theirs)
echo  [3] İşlemi tamamen iptal et (Abort)
echo.
set "conflict_choice="
set /p conflict_choice="Seçiminiz (1/2/3): "

if "!conflict_choice!"=="1" (
    echo [+] Yerel dosyalar (Ours) seçiliyor...
    git checkout --ours -- .
    git add .
    git commit -m "Conflict Resolved: Kept local changes"
    goto conflict_resolved
)

if "!conflict_choice!"=="2" (
    echo [+] Sunucudaki dosyalar (Theirs) seçiliyor...
    git checkout --theirs -- .
    if errorlevel 1 (
        echo [!] Kritik Hata: Checkout yapılamadı.
        echo Manuel kontrol için ana menüye dönülüyor.
        pause >nul
        exit /b 1
    )
    git add .
    git commit -m "Conflict Resolved: Kept remote changes"
    goto conflict_resolved
)

if "!conflict_choice!"=="3" (
    echo [+] Merge işlemi iptal ediliyor...
    git merge --abort
    echo [+] Proje eski haline döndürüldü.
    pause >nul
    exit /b 1
)
goto conflict_menu

:conflict_resolved
color 0B
echo [+] Çakışma başarıyla çözüldü!
timeout /t 2 >nul
exit /b 0

:wait_menu
echo.
echo Ana menüye dönmek için bir tuşa basın...
pause >nul
goto main_menu
