@echo off
setlocal
chcp 65001 >nul
pushd "%~dp0"
if exist ready.txt goto chat
echo Preparing NONT for Windows x64. Internet required during setup.
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop'; [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; function Fetch($url,$file,$hash){if(Test-Path $file){if((Get-FileHash $file).Hash -eq $hash){return}}; curl.exe -fL --retry 3 $url -o ($file+'.tmp'); if($LASTEXITCODE -ne 0 -or (Get-FileHash ($file+'.tmp')).Hash -ne $hash){throw $file}; Move-Item ($file+'.tmp') $file -Force}; Fetch 'https://www.python.org/ftp/python/3.12.10/python-3.12.10-embed-amd64.zip' 'embed.zip' '4acbed6dd1c744b0376e3b1cf57ce906f9dc9e95e68824584c8099a63025a3c3'; Expand-Archive -LiteralPath embed.zip -DestinationPath python -Force; $p=(Invoke-RestMethod 'https://pypi.org/pypi/pip/25.1.1/json').urls | Where-Object filename -eq 'pip-25.1.1-py3-none-any.whl'; Fetch $p.url 'pip.zip' '2913a38a2abf4ea6b64ab507bd9e967f3b53dc1ede74b01b0931e1ce548751af'; Set-Content python\python312._pth -Encoding ASCII -Value @('python312.zip','.','..','..\runtime','..\pip.zip','import site'); Fetch 'https://huggingface.co/Qwen/Qwen3-0.6B-GGUF/resolve/main/Qwen3-0.6B-Q8_0.gguf' 'q.gguf' '9465e63a22add5354d9bb4b99e90117043c7124007664907259bd16d043bb031'"
if errorlevel 1 goto fail
python\python.exe -m pip install --disable-pip-version-check --target runtime --upgrade --only-binary=:all: "https://github.com/abetlen/llama-cpp-python/releases/download/v0.3.38/llama_cpp_python-0.3.38-py3-none-win_amd64.whl#sha256=8c6a06b7128cd9dff06e9c3d918e6a7a7f95b39554a1bec12e84537df9a4bdf4" numpy==2.5.5 diskcache==5.6.3 jinja2==3.1.6 MarkupSafe==3.0.4 typing-extensions==4.16.0
if errorlevel 1 goto fail
python\python.exe -c "from llama_cpp import Llama; Llama(model_path='q.gguf',n_ctx=512,verbose=False)"
if errorlevel 1 goto fail
echo OK>ready.txt
:chat
if /i "%~1"=="setup" goto done
echo 1. NONT White Hat    2. Thai Chat
choice /c 12 /m "Select mode"
if errorlevel 2 (set "app=ThaiChat.py") else (set "app=NontHacker.py")
python\python.exe -X utf8 "%app%"
if errorlevel 1 goto fail
:done
popd
exit /b 0
:fail
echo Check the error above. See README.md for help.
if /i not "%~1"=="setup" pause
popd
exit /b 1