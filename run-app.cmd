@echo off
setlocal
cd /d "%~dp0"
set "FITNESS_DEVICE=%~1"
if not defined FITNESS_DEVICE set "FITNESS_DEVICE=chrome"

if not exist ".env" (
  echo Missing .env in the project folder.
  exit /b 1
)

for /f "usebackq eol=# tokens=1,* delims==" %%A in (".env") do (
  if "%%A"=="SUPABASE_URL" set "SUPABASE_URL=%%~B"
  if "%%A"=="SUPABASE_PUBLISHABLE_KEY" set "SUPABASE_PUBLISHABLE_KEY=%%~B"
  if "%%A"=="SENTRY_DSN" set "SENTRY_DSN=%%~B"
  if "%%A"=="SENTRY_ENVIRONMENT" set "SENTRY_ENVIRONMENT=%%~B"
  if "%%A"=="CLARITY_PROJECT_ID" set "CLARITY_PROJECT_ID=%%~B"
)

if not defined SUPABASE_URL (
  echo Add SUPABASE_URL to .env.
  exit /b 1
)
if not "%SUPABASE_PUBLISHABLE_KEY:~0,15%"=="sb_publishable_" (
  echo Set SUPABASE_PUBLISHABLE_KEY in .env to your sb_publishable_ key.
  exit /b 1
)
if not defined SENTRY_ENVIRONMENT set "SENTRY_ENVIRONMENT=development"
if not defined SENTRY_DSN echo Sentry is disabled. Add SENTRY_DSN to .env to enable it.
if not defined CLARITY_PROJECT_ID echo Clarity is disabled. Add CLARITY_PROJECT_ID to .env to enable it.

set "FITNESS_ARTIFACT="
if /i "%FITNESS_DEVICE%"=="apk" set "FITNESS_ARTIFACT=apk"
if /i "%FITNESS_DEVICE%"=="aab" set "FITNESS_ARTIFACT=appbundle"
if defined FITNESS_ARTIFACT (
  call flutter build %FITNESS_ARTIFACT% --release "--dart-define=SUPABASE_URL=%SUPABASE_URL%" "--dart-define=SUPABASE_PUBLISHABLE_KEY=%SUPABASE_PUBLISHABLE_KEY%" "--dart-define=SENTRY_DSN=%SENTRY_DSN%" "--dart-define=SENTRY_ENVIRONMENT=production" "--dart-define=CLARITY_PROJECT_ID=%CLARITY_PROJECT_ID%"
  exit /b
)

flutter run -d "%FITNESS_DEVICE%" "--dart-define=SUPABASE_URL=%SUPABASE_URL%" "--dart-define=SUPABASE_PUBLISHABLE_KEY=%SUPABASE_PUBLISHABLE_KEY%" "--dart-define=SENTRY_DSN=%SENTRY_DSN%" "--dart-define=SENTRY_ENVIRONMENT=%SENTRY_ENVIRONMENT%" "--dart-define=CLARITY_PROJECT_ID=%CLARITY_PROJECT_ID%"
