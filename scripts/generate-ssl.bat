@echo off
REM SSL 证书生成脚本（Windows 版本）
REM 用于生成自签名证书（开发/测试环境）

setlocal enabledelayedexpansion

set SSL_DIR=ssl
set CERT_FILE=%SSL_DIR%\cert.pem
set KEY_FILE=%SSL_DIR%\key.pem
set DAYS=365

echo.
echo ===== SSL 证书生成工具 =====
echo.

REM 检查 OpenSSL 是否已安装
where openssl >nul 2>&1
if errorlevel 1 (
    echo 错误：未找到 OpenSSL
    echo 请确保已安装 OpenSSL 并添加到环境变量中
    echo 下载地址：https://slproweb.com/products/Win32OpenSSL.html
    pause
    exit /b 1
)

REM 创建 ssl 目录
if not exist "%SSL_DIR%" (
    echo 创建 %SSL_DIR% 目录...
    mkdir "%SSL_DIR%"
)

REM 检查是否已存在证书
if exist "%CERT_FILE%" (
    if exist "%KEY_FILE%" (
        echo 警告：已存在证书文件
        echo 路径：
        echo   证书：%CERT_FILE%
        echo   密钥：%KEY_FILE%
        echo.
        set /p "REPLY=是否要重新生成？(y/N) "
        if not "!REPLY!"=="y" (
            if not "!REPLY!"=="Y" (
                echo 已取消
                exit /b 0
            )
        )
        echo 删除旧证书...
        del /f /q "%CERT_FILE%" "%KEY_FILE%"
    )
)

echo 生成自签名 SSL 证书...
echo 证书有效期：%DAYS% 天
echo.

REM 生成自签名证书
openssl req -x509 ^
    -newkey rsa:4096 ^
    -keyout "%KEY_FILE%" ^
    -out "%CERT_FILE%" ^
    -days %DAYS% ^
    -nodes ^
    -subj "/C=CN/ST=Beijing/L=Beijing/O=Organization/CN=localhost"

if errorlevel 1 (
    echo.
    echo 错误：证书生成失败
    pause
    exit /b 1
)

echo.
echo ✓ 证书生成完成！
echo.
echo 证书信息：
echo   证书文件：%CERT_FILE%
echo   密钥文件：%KEY_FILE%
echo   有效期：%DAYS% 天
echo.

echo 证书详情：
openssl x509 -in "%CERT_FILE%" -text -noout | findstr "Subject:" /c:"Issuer:" /c:"Not Before" /c:"Not After"

echo.
echo 提示：
echo 1. 这是自签名证书，仅用于开发/测试环境
echo 2. 生产环境应使用 Let's Encrypt 或其他权威 CA 的证书
echo 3. 使用此证书会在浏览器中显示"不安全"警告，这是正常的
echo.
echo 生产环境获取证书：
echo 使用 Certbot 获取 Let's Encrypt 证书：
echo   certbot certonly --standalone -d your-domain.com
echo 然后将证书文件复制到 ssl\ 目录
echo.
pause
