@echo off
echo Setting PORT to 3001...
set PORT=3001
set APP_PORT=3001
set FRONTEND_PORT=3001

echo Starting Backstage on port 3001...
echo Frontend URL: http://localhost:3001
echo Backend URL: http://localhost:7008
echo.

yarn start
