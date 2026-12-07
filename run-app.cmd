@echo off
setlocal
cd /d "%~dp0"

if not exist ".env" (
  echo Missing .env in the project folder.
  exit /b 1
)

for /f "usebackq eol=# tokens=1,* delims==" %%A in (".env") do (
  if "%%A"=="SUPABASE_URL" set "SUPABASE_URL=%%~B"
  if "%%A"=="SUPABASE_PUBLISHABLE_KEY" set "SUPABASE_PUBLISHABLE_KEY=%%~B"
  if "%%A"=="SENTRY_DSN" set "SENTRY_DSN=%%~B"
  if "%%A"=="SENTRY_ENVIRONMENT" set "SENTRY_ENVIRONMENT=%%~B"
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

flutter run -d chrome "--dart-define=SUPABASE_URL=%SUPABASE_URL%" "--dart-define=SUPABASE_PUBLISHABLE_KEY=%SUPABASE_PUBLISHABLE_KEY%" "--dart-define=SENTRY_DSN=%SENTRY_DSN%" "--dart-define=SENTRY_ENVIRONMENT=%SENTRY_ENVIRONMENT%"
