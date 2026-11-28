@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
title Unreal Project Master Control Panel
color 0B

:main_menu
cls
echo ======================================================
echo           UNREAL ENGINE PROJE YONETİCİSİ
echo ======================================================
echo.
echo  [1] Sunucudan Çek (Pull + Merge + Push)
echo  [2] Sunucuya At (Pull([1]) + Status + Add + Commit + Push)
echo  [3] Projeyi Aç (Pull([1]) + Çalıştır + Otomatik Push Onayı)
echo  [Q] Çıkış
echo.
set /p choice="Seçiminizi yapın (1/2/3/Q): "

if /I "!choice!"=="1" goto scenario_1
if /I "!choice!"=="2" goto push_process
if /I "!choice!"=="3" goto scenario_3
if /I "!choice!"=="Q" exit
goto main_menu

:scenario_1
echo.
echo [+] Sunucudan veriler çekiliyor...
git fetch origin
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
set /p merge_confirm="Pull ve Merge başarıyla tamamlandı. Sonuçlar sunucuya senkronize edilsin mi? (E/H): "
if /I "!merge_confirm!"=="H" (
    echo [+] Push işlemi iptal edildi. Sadece bilgisayarında güncellendi.
    pause >nul
    goto main_menu
)
if /I "!merge_confirm!" neq "E" goto ask_merge_push

echo [+] Merge bilgisi sunucuya senkronize ediliyor...
git push
echo [+] İşlem tamamlandı. Ana menüye dönmek için bir tuşa basın...
pause >nul
goto main_menu

:scenario_3
echo.
echo [+] Sunucudan veriler çekiliyor...
git fetch origin
git merge origin/main
if errorlevel 1 (
    call :conflict_menu
    if errorlevel 1 goto main_menu
)

echo.
echo [+] Unreal Engine başlatılıyor... Lütfen projeyi kapatana kadar bu pencereyi AÇIK BIRAKIN.
start /wait "" "C:\Program Files\Epic Games\UE_5.6\Engine\Binaries\Win64\UnrealEditor.exe" "%CD%\DustInTime.uproject"

:ask_push
echo.
set /p push_choice="Motor kapandı. Yaptığın değişiklikler sunucuya gönderilsin mi? (E/H): "
if /I "!push_choice!"=="E" goto push_process
if /I "!push_choice!"=="H" (
    echo [+] Gönderim iptal edildi. Git çıktılarını inceleyebilirsiniz.
    pause >nul
    goto main_menu
)
goto ask_push

:push_process
echo.
echo ======================================================
echo             YEDEKLEME VE YÜKLEME İŞLEMİ
echo ======================================================
echo [+] Push öncesi son sunucu kontrolleri yapılıyor...
git fetch origin
git merge origin/main
if errorlevel 1 (
    call :conflict_menu
    if errorlevel 1 goto main_menu
)

echo.
echo ------------------------------------------------------
echo [+] GÖNDERİLECEK DOSYALAR (Git Status):
git status
echo ------------------------------------------------------
echo.

:ask_status_confirm
set /p status_confirm="Yukarıdaki değişiklikleri paketleyip (commit) sunucuya göndermeyi onaylıyor musun? (E/H): "
if /I "!status_confirm!"=="H" (
    echo [+] İşlem iptal edildi. Hiçbir dosya gönderilmedi.
    pause >nul
    goto main_menu
)
if /I "!status_confirm!" neq "E" goto ask_status_confirm

git add .
set /p commit_msg="Değişiklikleri anlat (Boş bırakırsan 'Güncelleme' yazılır): "
if "!commit_msg!"=="" set commit_msg=Güncelleme %date% %time%
git commit -m "!commit_msg!"

:push_retry
echo [+] GitHub'a gönderiliyor...
git push
if errorlevel 1 (
    color 0C
    echo.
    echo !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    echo     HATA: Dosyalar gönderilemedi. Bağlantıyı kontrol edin.
    echo !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    set /p retry="Tekrar denemek ister misin? (E/H): "
    if /I "!retry!"=="E" (
        color 0B
        goto push_retry
    ) else (
        echo [+] İşlem iptal edildi.
        pause >nul
    )
) else (
    color 0A
    echo.
    echo [BAŞARILI] Her şey buluta gönderildi!
    pause >nul
)
color 0B
goto main_menu

:conflict_menu
color 0C
echo.
echo !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
echo   HATA: Çakışma (Merge Conflict) tespit edildi!
echo !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
echo.
echo Seçim yapın:
echo  [1] Benimkileri koru (Ours)
echo  [2] Sunucudakileri al (Theirs)
echo  [3] İşlemi tamamen iptal et (Abort)
echo.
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
        echo Manuel kontrol için terminal açık bırakılıyor.
        pause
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
    pause
    exit /b 1
)
goto conflict_menu

:conflict_resolved
color 0B
echo [+] Çakışma başarıyla çözüldü!
timeout /t 2 >nul
exit /b 0