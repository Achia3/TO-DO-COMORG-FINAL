@echo off
echo.
echo ========================================
echo   Assembly TODO Server
echo ========================================
echo.
echo Starting server...
start "" /MIN todo-server.exe
echo.
echo Waiting for server to start...
timeout /t 3 /nobreak >nul
echo.
echo Opening browser...
start http://localhost:8080
echo.
echo Server is running!
echo Close the server window to stop it.
echo.
pause
