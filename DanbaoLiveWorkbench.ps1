# 蛋抱工作台 - 一键开播 / 设备检查 / 参数备忘
try { ('script start ' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss')) | Out-File (Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) 'start.log') -Encoding UTF8 -Append } catch {}
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()
try { [System.Windows.Forms.Application]::SetUnhandledExceptionMode([System.Windows.Forms.UnhandledExceptionMode]::CatchException) } catch {}
[System.Windows.Forms.Application]::add_ThreadException({
  param($sender,$e)
  try {
    $logDir = Split-Path -Parent $MyInvocation.MyCommand.Path
    if (-not $logDir) { $logDir = $env:TEMP }
    ($e.Exception | Out-String) | Out-File -FilePath (Join-Path $logDir 'error.log') -Encoding UTF8 -Append
  } catch {}
})

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$configPath = Join-Path $scriptDir 'config.json'
trap { try { ($_ | Out-String) | Out-File -FilePath (Join-Path $scriptDir 'error.log') -Encoding UTF8 } catch {}; break }

# 启动文件已处理网络来源标记；这里不再每次打开都扫文件夹，避免拖慢启动

$defaultConfig = [ordered]@{
  apps = @(
    [ordered]@{ name='OBS'; path='C:\Users\Public\Desktop\OBS Studio.lnk'; process='obs64'; args='--startvirtualcam'; url='https://obsproject.com/download'; downloadUrl='https://cdn-fastly.obsproject.com/downloads/OBS-Studio-31.1.2-Windows-x64-Installer.exe'; downloadPage='https://obsproject.com/download' },
    [ordered]@{ name='快手直播伴侣'; path=''; process='快手直播伴侣'; args=''; url='https://live.kuaishou.com/live-partner'; downloadUrl='https://d4.a.kwimgs.com/kos/nlav12667/5.20.1/KwaiLive-Setup-5.20.1.1917-ReleaseFull.exe'; downloadPage='https://live.kuaishou.com/live-partner' },
    [ordered]@{ name='Studio声卡'; path=''; process='Studio One'; args=''; url='https://www.presonus.com/en/studio-one.html'; downloadUrl=''; downloadPage='https://www.presonus.com/en/studio-one.html' },
    [ordered]@{ name='酷狗音乐'; path=''; process='KuGou'; args=''; url='https://www.kugou.com/'; downloadUrl='https://download.kugou.com/download/kugou_pc'; downloadPage='https://www.kugou.com/' },
    [ordered]@{ name='小红花音效助手'; path='C:\Users\Public\Desktop\小红花音效助手.lnk'; process='小红花音效助手'; args=''; url='https://yx.xddck.com/'; downloadUrl=''; downloadPage='https://yx.xddck.com/' },
    [ordered]@{ name='微信'; path='C:\Users\Public\Desktop\微信.lnk'; process='Weixin'; args=''; url='https://pc.weixin.qq.com/'; downloadUrl='https://dldir1v6.qq.com/weixin/Windows/WeChatSetup.exe'; downloadPage='https://pc.weixin.qq.com/' },
    [ordered]@{ name='直播伴侣'; path='C:\Users\Public\Desktop\直播伴侣.lnk'; process='直播伴侣'; args=''; url='https://streamingtool.douyin.com/'; downloadUrl=''; downloadPage='https://streamingtool.douyin.com/' },
    [ordered]@{ name='快手'; path=''; process='快手'; args=''; url='https://www.kuaishou.com/cn'; downloadUrl=''; downloadPage='https://www.kuaishou.com/cn' },
    [ordered]@{ name='抖音'; path=''; process='douyin'; args=''; url='https://www.douyin.com/'; downloadUrl=''; downloadPage='https://www.douyin.com/' },
    [ordered]@{ name='剪映专业版'; path=''; process='JianyingPro'; args=''; url='https://www.capcut.cn/'; downloadUrl=''; downloadPage='https://www.capcut.cn/download' },
    [ordered]@{ name='AIRumo'; path=''; process='airumo'; args=''; url='https://airumo.cn/'; downloadUrl='https://airumo-desktop.oss-cn-beijing.aliyuncs.com/production/desktop/stable/2.2.15/windows-x64/c0f96473387f58cf-AIRumo-2.2.15-win-x64.exe'; downloadPage='https://airumo.cn/' },
    [ordered]@{ name='WorkBuddy'; path='C:\Users\Public\Desktop\WorkBuddy.lnk'; process='WorkBuddy-app'; args=''; url='https://www.workbuddy.cn/download'; downloadUrl=''; downloadPage='https://www.workbuddy.cn/download' },
    [ordered]@{ name='Codex汉化'; path=''; process='codex'; args=''; url=''; downloadUrl=''; downloadPage='' },
    [ordered]@{ name='ChatGPT'; path=''; process='ChatGPT'; args=''; url='https://chatgpt.com/download'; downloadUrl='https://get.microsoft.com/installer/download/9PLM9XGG6VKS'; downloadPage='https://chatgpt.com/download' },
    [ordered]@{ name='Claude'; path=''; process='Claude'; args=''; url='https://claude.com/download'; downloadUrl=''; downloadPage='https://claude.com/download' },
    [ordered]@{ name='Gemini'; path=''; process='Gemini'; args=''; url='https://gemini.google/desktop'; downloadUrl=''; downloadPage='https://gemini.google/desktop' },
    [ordered]@{ name='豆包'; path=''; process='Doubao'; args=''; url='https://www.doubao.com/download/desktop'; downloadUrl=''; downloadPage='https://www.doubao.com/download/desktop' },
    [ordered]@{ name='即梦'; path=''; process='jmai'; args=''; url='https://jimeng.jianying.com/ai-tool/desktop'; downloadUrl=''; downloadPage='https://jimeng.jianying.com/ai-tool/desktop' },
    [ordered]@{ name='CC Switch'; path=''; process='CC Switch'; args=''; url='https://github.com/farion1231/cc-switch/releases'; downloadUrl=''; downloadPage='https://github.com/farion1231/cc-switch/releases' },
    [ordered]@{ name='汽水音乐'; path=''; process='汽水音乐'; args=''; url='https://www.qishui.com/download'; downloadUrl=''; downloadPage='https://www.qishui.com/download' },
    [ordered]@{ name='QQ'; path='C:\Users\Public\Desktop\QQ.lnk'; process='QQ'; args=''; url='https://im.qq.com/pcqq/'; downloadUrl=''; downloadPage='https://im.qq.com/pcqq/' },
    [ordered]@{ name='NVIDIA App'; path='C:\Program Files\NVIDIA Corporation\NVIDIA App\CEF\NVIDIA App.exe'; process='NVIDIA App'; args=''; url='https://www.nvidia.com/en-us/software/nvidia-app/'; downloadUrl=''; downloadPage='https://www.nvidia.com/en-us/software/nvidia-app/' },
    [ordered]@{ name='Wink'; path='C:\Users\Public\Desktop\Wink.lnk'; process='Wink'; args=''; url='https://wink.meitu.com/'; downloadUrl='https://winkstudio-dl.meitudata.com/dl/win/wink-setup.exe'; downloadPage='https://wink.meitu.com/' },
    [ordered]@{ name='向日葵'; path='C:\Users\Public\Desktop\向日葵远程控制.lnk'; process='SunloginClient'; args=''; url='https://sunlogin.oray.com/download'; downloadUrl=''; downloadPage='https://sunlogin.oray.com/download' },
    [ordered]@{ name='Steam'; path='C:\Users\Public\Desktop\Steam.lnk'; process='Steam'; args=''; url='https://store.steampowered.com/about/'; downloadUrl='https://cdn.akamai.steamstatic.com/client/installer/SteamSetup.exe'; downloadPage='https://store.steampowered.com/about/' },
    [ordered]@{ name='小红书'; path='C:\Users\Public\Desktop\小红书.lnk'; process='小红书'; args=''; url='https://www.xiaohongshu.com/'; downloadUrl=''; downloadPage='https://www.xiaohongshu.com/' },
    [ordered]@{ name='ToDesk'; path='C:\Users\Public\Desktop\ToDesk.lnk'; process='ToDesk'; args=''; url='https://www.todesk.com/download.html'; downloadUrl='https://dl.todesk.com/windows/ToDesk_Setup.exe'; downloadPage='https://www.todesk.com/download.html' },
    [ordered]@{ name='美图秀秀'; path='C:\Users\Public\Desktop\美图秀秀.lnk'; process='美图秀秀'; args=''; url='https://pc.meitu.com/download/'; downloadUrl=''; downloadPage='https://pc.meitu.com/download/' },
    [ordered]@{ name='百度网盘'; path=''; process='BaiduNetdisk'; args=''; url='https://pan.baidu.com/download'; downloadUrl=''; downloadPage='https://pan.baidu.com/download' },
    [ordered]@{ name='驱动总裁'; path='C:\Users\Public\Desktop\驱动总裁.lnk'; process='驱动总裁'; args=''; url='https://www.sysceo.com/dc'; downloadUrl=''; downloadPage='https://www.sysceo.com/dc' },
    [ordered]@{ name='Marvis'; path=''; process='Marvis'; args=''; url='https://marvis.qq.com/download'; downloadUrl=''; downloadPage='https://marvis.qq.com/download' },
    [ordered]@{ name='像素蛋糕'; path=''; process='像素蛋糕'; args=''; url='https://www.pixcakeai.com/download'; downloadUrl=''; downloadPage='https://www.pixcakeai.com/download' },
    [ordered]@{ name='像素吐司'; path=''; process='像素吐司'; args=''; url='https://www.pixcakeai.com/download'; downloadUrl=''; downloadPage='https://www.pixcakeai.com/download' },
    [ordered]@{ name='WPS'; path=''; process='wps'; args=''; url='https://pc.wps.cn/'; downloadUrl='https://official-package.wpscdn.cn/wps/download/WPS_Setup.exe'; downloadPage='https://pc.wps.cn/' },
    [ordered]@{ name='哔哩哔哩'; path='C:\Users\Public\Desktop\哔哩哔哩.lnk'; process='哔哩哔哩'; args=''; url='https://www.bilibili.com/'; downloadUrl=''; downloadPage='https://www.bilibili.com/' },
    [ordered]@{ name='SakuraCat'; path='C:\Users\Public\Desktop\SakuraCat.lnk'; process='SakuraCat'; args=''; url='https://sakuracat.com/download'; downloadUrl='https://file.cat-cdn.com/2.4.9/com.sakuracat.app-2.4.9-windows-setup.exe'; downloadPage='https://sakuracat.com/download' },
    [ordered]@{ name='Muse'; path=''; process='Muse'; args=''; url='https://muse.ai'; downloadUrl=''; downloadPage='https://muse.ai' }
  )
  notes = "顺序：先灯光，后相机，再OBS，再美颜"
}

function Load-Config {
  if (Test-Path $configPath) {
    try {
      $cfg = Get-Content $configPath -Raw -Encoding UTF8 | ConvertFrom-Json
      # ChatPPT 不要了，旧配置里删掉，换成 ChatGPT
      $cfg.apps = @($cfg.apps | Where-Object { $_.name -ne 'ChatPPT' })
      # 旧配置没有的新程序自动补上
      foreach ($def in $defaultConfig.apps) {
        $exist = $cfg.apps | Where-Object { $_.name -eq $def.name } | Select-Object -First 1
        if (-not $exist) {
          $cfg.apps += ($def | ConvertTo-Json | ConvertFrom-Json)
        } else {
          # 官网/下载地址以新版为准，覆盖旧配置里的登录页地址
          foreach ($k in @('url','downloadUrl','downloadPage')) {
            if ($exist.PSObject.Properties[$k]) { $exist.$k = $def.$k }
            else { $exist | Add-Member -NotePropertyName $k -NotePropertyValue $def.$k }
          }
        }
      }
      return $cfg
    } catch {}
  }
  return ($defaultConfig | ConvertTo-Json -Depth 5 | ConvertFrom-Json)
}
function Save-Config($cfg) {
  $cfg | ConvertTo-Json -Depth 5 | Out-File $configPath -Encoding UTF8
}
function Get-WorkbenchIconPath {
  foreach ($n in @('workbench.ico','蛋抱工作台.ico','蛋抱直播工作台.ico')) {
    $ip = Join-Path $scriptDir $n
    if (Test-Path $ip) { return $ip }
  }
  return $null
}
$config = Load-Config

# 版本号和自动更新：打开时联网查公开仓库，有新版下载覆盖自己并重启；查不到不影响使用
$script:WorkbenchVersion = '1.1.18'
$script:UpdateRepo = 'danbao0906/danbao-live-workbench'
$script:SelfPath = $MyInvocation.MyCommand.Path
function Test-WorkbenchUpdate {
  if ($env:DANBAO_NO_UPDATE -eq '1') { return }
  try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $remoteVersion = $null
    foreach ($base in @("https://raw.githubusercontent.com/$script:UpdateRepo/main", "https://cdn.jsdelivr.net/gh/$script:UpdateRepo@main")) {
      try {
        $r = Invoke-WebRequest -Uri "$base/version.txt" -UseBasicParsing -TimeoutSec 4
        $v = ([string]$r.Content).Trim()
        if ($v -match '^\d+\.\d+\.\d+$') { $remoteVersion = $v; $script:UpdateBase = $base; break }
      } catch {}
    }
    $script:RemoteVersion = $remoteVersion
    if (-not $remoteVersion) { return }
    if ([version]$remoteVersion -le [version]$script:WorkbenchVersion) { return }
    if (-not $script:ApplyUpdateNow) { $script:UpdatePending = $true; return }
    $resp = Invoke-WebRequest -Uri "$script:UpdateBase/DanbaoLiveWorkbench.ps1" -UseBasicParsing -TimeoutSec 30
    $newCode = ([string]$resp.Content).TrimStart([char]0xFEFF)
    if ($newCode.Length -lt 50000) { return }
    if ($newCode -notmatch '蛋抱工作台') { return }
    if ($newCode -notmatch [regex]::Escape("WorkbenchVersion = '$remoteVersion'")) { return }
    $selfPath = $script:SelfPath
    if (-not $selfPath -or -not (Test-Path $selfPath)) { return }
    $backupPath = Join-Path $scriptDir '蛋抱直播工作台-旧一版.txt'
    try { Copy-Item $selfPath $backupPath -Force } catch {}
    $newCode = $newCode -replace "`r?`n", "`r`n"
    [IO.File]::WriteAllText($selfPath, $newCode, (New-Object Text.UTF8Encoding($true)))
    $codeTxt = Join-Path $scriptDir '蛋抱直播工作台-代码.txt'
    if (Test-Path $codeTxt) { try { [IO.File]::WriteAllText($codeTxt, $newCode, (New-Object Text.UTF8Encoding($true))) } catch {} }
    $restartEnc = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes("& '" + ($selfPath -replace "'","''") + "'"))
    Start-Process 'powershell.exe' -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-EncodedCommand',$restartEnc)
    exit
  } catch {}
}
Test-WorkbenchUpdate

# 每次打开修复桌面/自启动快捷方式：照片图标 + 双击能开
# 快捷方式参数和图标路径只用纯英文：启动路径用 EncodedCommand 编码（中文安装目录/中文用户名也不会变问号），图标复制到 Public 英文目录
try {
  if ($env:DANBAO_NO_SHORTCUT -eq '1') { throw 'skip shortcut repair' }
  $desktopDir = [Environment]::GetFolderPath('Desktop')
  $startupDir = [Environment]::GetFolderPath('Startup')
  $icoSrc = Join-Path $scriptDir 'workbench.ico'
  if (-not (Test-Path $icoSrc)) { $icoSrc = Join-Path $scriptDir '蛋抱工作台.ico' }
  if (-not (Test-Path $icoSrc)) { $icoSrc = Join-Path $scriptDir '蛋抱直播工作台.ico' }
  $publicRoot = $env:PUBLIC
  if (-not $publicRoot) { $publicRoot = 'C:\Users\Public' }
  $iconDir = Join-Path $publicRoot 'DanbaoWorkbench'
  $iconPath = Join-Path $iconDir 'workbench.ico'
  if (Test-Path $icoSrc) {
    try {
      if (-not (Test-Path $iconDir)) { [void][IO.Directory]::CreateDirectory($iconDir) }
      Copy-Item $icoSrc $iconPath -Force
    } catch { $iconPath = $icoSrc }
  } else { $iconPath = $null }
  # 图标路径含中文也能用：快捷方式在本进程里用 Unicode 写，不走命令行，不会变问号
  $workDir = 'C:\Windows'
  if ($iconDir -notmatch '[^\x00-\x7F]' -and (Test-Path $iconDir)) { $workDir = $iconDir }
  $selfPathEsc = $MyInvocation.MyCommand.Path -replace "'", "''"
  $launch = "& '" + $selfPathEsc + "'"
  $enc = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($launch))
  $lnkArgs = '-NoProfile -ExecutionPolicy Bypass -EncodedCommand ' + $enc
  $shell = New-Object -ComObject WScript.Shell
  $lnkTargets = @()
  if ($desktopDir) {
    $deskLnk = Join-Path $desktopDir '蛋抱工作台.lnk'
    if (Test-Path $deskLnk) { $lnkTargets += $deskLnk }
    $oldLnk = Join-Path $desktopDir '蛋抱直播工作台.lnk'
    if (Test-Path $oldLnk) { $lnkTargets += $oldLnk }
  }
  if ($startupDir) {
    $startLnk = Join-Path $startupDir '蛋抱工作台.lnk'
    if (Test-Path $startLnk) { $lnkTargets += $startLnk }
  }
  foreach ($lnkPath in $lnkTargets) {
    $lnk = $shell.CreateShortcut($lnkPath)
    # 图标没坏就不重写：反复重写指向脚本的快捷方式会被安全软件当可疑文件删掉，桌面图标就没了
    $curTarget = $lnk.TargetPath
    $curArgs = $lnk.Arguments
    $curIcon = $lnk.IconLocation
    $targetOk = $curTarget -and (Test-Path $curTarget) -and ($curTarget -notmatch '\?') -and (($curArgs -match 'EncodedCommand') -or ($curTarget -like '*启动工作台.bat'))
    $iconOk = $curIcon -and ($curIcon -match 'workbench\.ico') -and ($curIcon -notmatch '\?')
    if ($targetOk -and $iconOk) { continue }
    $lnk.TargetPath = 'C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe'
    $lnk.Arguments = $lnkArgs
    $lnk.WindowStyle = 1
    $lnk.WorkingDirectory = $workDir
    $lnk.Description = 'Danbao Workbench'
    if ($iconPath) { $lnk.IconLocation = "$iconPath,0" }
    $lnk.Save()
  }
} catch {}
# 不在每次打开时写配置文件；有改动或关闭时再保存，启动更快

$form = New-Object System.Windows.Forms.Form
$form.Text = "蛋抱工作台 v$script:WorkbenchVersion"
# 固定普通大小居中，关掉自动缩放：避免坐标被放大后按钮重叠（截图里乱套就是这个）
$form.AutoScaleMode = [System.Windows.Forms.AutoScaleMode]::None
$script:workArea = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
$formW = [math]::Min(1150, $script:workArea.Width - 40)
$formH = [math]::Min(820, $script:workArea.Height - 40)
$form.ClientSize = New-Object System.Drawing.Size($formW, $formH)
$form.MinimumSize = New-Object System.Drawing.Size([math]::Min(900,$script:workArea.Width-20), [math]::Min(650,$script:workArea.Height-20))
$form.StartPosition = 'Manual'
$form.WindowState = 'Normal'
$form.ShowInTaskbar = $true
$form.Location = New-Object System.Drawing.Point(($script:workArea.X + [int](($script:workArea.Width - $form.Width)/2)), ($script:workArea.Y + [int](($script:workArea.Height - $form.Height)/2)))
$script:contentW = $form.ClientSize.Width - 48
$script:sx = $script:contentW / 1232
$script:fontScale = 1.0
function SX($v) { return [int]($v * $script:sx) }
$form.SuspendLayout()
$form.Add_FormClosing({
  try {
    $win = [ordered]@{ w=1150; h=820; x=$form.Location.X; y=$form.Location.Y }
    if ($config.PSObject.Properties['window']) { $config.window = $win }
    else { $config | Add-Member -NotePropertyName window -NotePropertyValue $win }
    Save-Config $config
  } catch {}
})
$form.BackColor = [System.Drawing.Color]::FromArgb(18,22,38)
$form.ForeColor = [System.Drawing.Color]::White
$form.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 10)
$form.AutoScroll = $true
$form.AutoScrollMinSize = New-Object System.Drawing.Size($form.ClientSize.Width, 1500)
try {
  $icoPath = Get-WorkbenchIconPath
  if ($icoPath) { $form.Icon = New-Object System.Drawing.Icon($icoPath) }
} catch {}

$title = New-Object System.Windows.Forms.Label
$title.Text = "蛋抱工作台 v$script:WorkbenchVersion"
$title.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 20, [System.Drawing.FontStyle]::Bold)
$title.Location = New-Object System.Drawing.Point(24,12)
$title.AutoSize = $true
$form.Controls.Add($title)

$hint = New-Object System.Windows.Forms.Label
$hint.Text = '分类横排在顶部，鼠标放分类上显示该类按钮；系统工具在最底下。软件按钮单击看信息、双击打开、右键关窗口/关程序；系统工具单击直接执行。绿点=运行中；「运行中」只显示工作台名单里正在运行的软件，第一个是工作台自己。路径不对时按住Shift单击按钮重新选。'
$hint.Location = New-Object System.Drawing.Point(24,50)
$hint.Size = New-Object System.Drawing.Size($script:contentW, 32)
$hint.AutoSize = $false
$hint.ForeColor = [System.Drawing.Color]::FromArgb(170,180,210)
$form.Controls.Add($hint)

# 一键开播大按钮 + 步骤状态
$bigBtn = New-Object System.Windows.Forms.Button
$bigBtn.Text = '一键开播'
$bigBtn.Size = New-Object System.Drawing.Size((SX 420),62)
$bigBtn.Location = New-Object System.Drawing.Point(24,88)
$bigBtn.BackColor = [System.Drawing.Color]::FromArgb(200,60,80)
$bigBtn.ForeColor = [System.Drawing.Color]::White
$bigBtn.FlatStyle = 'Flat'
$bigBtn.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 22, [System.Drawing.FontStyle]::Bold)
$form.Controls.Add($bigBtn)

$stepLabel = New-Object System.Windows.Forms.Label
$stepLabel.Text = "顺序：OBS → 虚拟摄像头 → 快手直播伴侣 → Studio声卡 → 酷狗 → 小红花 → 微信"
$stepLabel.Location = New-Object System.Drawing.Point((24 + (SX 436)),94)
$stepLabel.Size = New-Object System.Drawing.Size(($script:contentW - (SX 436)),52)
$stepLabel.ForeColor = [System.Drawing.Color]::FromArgb(200,210,240)
$form.Controls.Add($stepLabel)

$statusLabels = @{}
$appButtons = @{}

function Test-Running($procName) {
  if (-not $procName) { return $false }
  return [bool](Get-Process -Name $procName -ErrorAction SilentlyContinue)
}
$script:procIconCache = @{}
$script:runningSignature = '__none__'
$script:lastRunningCount = 1
$script:protectedProcs = @('idle','system','registry','memory compression','secure system','smss','csrss','wininit','winlogon','services','lsass','svchost','dwm','fontdrvhost')
function Is-ProtectedProcess($procName) {
  if (-not $procName) { return $true }
  return ($script:protectedProcs -contains $procName.ToLower())
}
function Get-ProcIcon($procName, $path) {
  $key = $procName.ToLower()
  if ($script:procIconCache.ContainsKey($key)) { return $script:procIconCache[$key] }
  $bmp = $null
  try {
    if ($path -and (Test-Path $path)) {
      $ico = [System.Drawing.Icon]::ExtractAssociatedIcon($path)
      if ($ico) {
        $raw = $ico.ToBitmap()
        $bmp = New-Object System.Drawing.Bitmap($raw, 24, 24)
        $raw.Dispose(); $ico.Dispose()
      }
    }
  } catch {}
  $script:procIconCache[$key] = $bmp
  return $bmp
}
$script:iconQueue = New-Object System.Collections.Queue
function Queue-ButtonIcon($btn, $procName, $path) {
  if (-not $path) { return }
  $key = $procName.ToLower()
  if ($script:procIconCache.ContainsKey($key)) {
    $bmp = $script:procIconCache[$key]
    if ($bmp -and -not $btn.IsDisposed) {
      $btn.Image = $bmp; $btn.ImageAlign = 'MiddleLeft'; $btn.Padding = New-Object System.Windows.Forms.Padding(28,0,0,0)
    }
    return
  }
  $script:iconQueue.Enqueue(@{ btn=$btn; name=$procName; path=$path })
  Start-IconQueueTimer
}
function Start-IconQueueTimer {
  if (-not $script:iconQueueTimer) {
    $script:iconQueueTimer = New-Object System.Windows.Forms.Timer
    $script:iconQueueTimer.Interval = 60
    $script:iconQueueTimer.Add_Tick({
      if ($script:iconQueue.Count -eq 0) { $script:iconQueueTimer.Stop(); return }
      $job = $script:iconQueue.Dequeue()
      try {
        if ($job.btn -and -not $job.btn.IsDisposed) {
          $bmp = Get-ProcIcon $job.name $job.path
          if ($bmp) {
            $job.btn.Image = $bmp; $job.btn.ImageAlign = 'MiddleLeft'
            $job.btn.Padding = New-Object System.Windows.Forms.Padding(28,0,0,0)
          }
        }
      } catch {}
      if ($script:iconQueue.Count -eq 0) { $script:iconQueueTimer.Stop() }
    })
  }
  if (-not $script:iconQueueTimer.Enabled) { $script:iconQueueTimer.Start() }
}
function Ensure-ProcDisplayMap {
  if ($script:procDisplayMap) { return }
  $script:procDisplayMap = @{}
  foreach ($a in $config.apps) {
    if ($a.process) { $script:procDisplayMap[$a.process.ToLower()] = $a.name }
  }
  $script:procDisplayMap['com.sakuracat.app'] = 'SakuraCat'
  $script:procDisplayMap['sakuracat'] = 'SakuraCat'
  $script:procDisplayMap['wechat'] = '微信'
  $script:procDisplayMap['weixin'] = '微信'
  $script:procDisplayMap['muse'] = 'Muse'
}
function Apply-ProcessData($procRows, $force) {
  Ensure-ProcDisplayMap
  $groups = @{}
  foreach ($p in @($procRows)) {
    if (-not $p -or -not $p.name) { continue }
    $key = ([string]$p.name).ToLower()
    if (-not $script:procDisplayMap.ContainsKey($key)) { continue }
    $g = $groups[$key]
    if (-not $g) {
      $g = [pscustomobject]@{ display=$script:procDisplayMap[$key]; process=[string]$p.name; count=0; mem=[int64]0; hasWindow=$false; title=''; path=''; isSelf=$false }
      $groups[$key] = $g
    }
    $g.count++
    try { $g.mem += [int64]$p.mem } catch {}
    if ($p.hasWindow) {
      $g.hasWindow = $true
      if (-not $g.title -and $p.title) { $g.title = [string]$p.title }
      if (-not $g.path -and $p.path) { $g.path = [string]$p.path }
    }
  }
  $groupList = @($groups.Values | Sort-Object @{Expression='hasWindow'; Descending=$true}, @{Expression='display'; Ascending=$true})
  $runningSet = @{}
  foreach ($g in $groupList) {
    $runningSet[$g.process.ToLower()] = $true
    foreach ($a in $config.apps) { if ($a.name -eq $g.display -and $a.process) { $runningSet[$a.process.ToLower()] = $true } }
  }
  if (-not $script:colorRunning) {
    $script:colorRunning = [System.Drawing.Color]::FromArgb(80,230,140)
    $script:colorStopped = [System.Drawing.Color]::FromArgb(150,160,190)
  }
  foreach ($app in $config.apps) {
    $lbl = $statusLabels[$app.name]
    if ($null -eq $lbl) { continue }
    $isRun = ($app.process -and $runningSet.ContainsKey($app.process.ToLower()))
    $newText = if ($isRun) { '● 运行中' } else { '○ 未运行' }
    if ($lbl.Text -ne $newText) {
      $lbl.Text = $newText
      $lbl.ForeColor = if ($isRun) { $script:colorRunning } else { $script:colorStopped }
    }
  }
  $selfItem = [pscustomobject]@{ display='蛋抱工作台'; process='__self__'; count=1; mem=[int64]0; hasWindow=$true; title='蛋抱工作台'; path=''; isSelf=$true }
  $running = @($selfItem) + @($groupList)
  $script:lastRunningCount = $running.Count
  $script:lastRefreshAt = Get-Date
  if (Get-Command Update-RunningPanel -ErrorAction SilentlyContinue) { Update-RunningPanel $running $force }
}
$script:refreshBusy = $false
$script:refreshPendingForce = $false
$script:refreshPendingCallback = $null
$script:lastRefreshAt = [datetime]::MinValue
function Refresh-Status($force, $onDone) {
  # 后台查进程，界面先出来、切换分类不卡；查完再回界面更新绿点
  if ($script:refreshBusy) {
    if ($force) { $script:refreshPendingForce = $true }
    if ($onDone) { $script:refreshPendingCallback = $onDone }
    return
  }
  $script:refreshBusy = $true
  $script:refreshForce = [bool]$force
  $script:refreshCallback = $onDone
  try {
    $script:refreshPS = [powershell]::Create()
    [void]$script:refreshPS.AddScript({
      param($selfPid)
      $rows = New-Object System.Collections.ArrayList
      foreach ($p in @(Get-Process -ErrorAction SilentlyContinue)) {
        if ($p.Id -eq $selfPid) { continue }
        $hasWin = $false; $title = ''; $path = ''; $mem = [int64]0
        try { $mem = [int64]$p.WorkingSet64 } catch {}
        try {
          if ($p.MainWindowHandle -ne 0) {
            $hasWin = $true
            try { $title = [string]$p.MainWindowTitle } catch {}
            try { $path = [string]$p.Path } catch {}
          }
        } catch {}
        [void]$rows.Add([pscustomobject]@{ name=[string]$p.ProcessName; mem=$mem; hasWindow=$hasWin; title=$title; path=$path })
      }
      return ,$rows.ToArray()
    }).AddArgument($PID)
    $script:refreshHandle = $script:refreshPS.BeginInvoke()
  } catch {
    $script:refreshBusy = $false
    return
  }
  if (-not $script:refreshPollTimer) {
    $script:refreshPollTimer = New-Object System.Windows.Forms.Timer
    $script:refreshPollTimer.Interval = 80
    $script:refreshPollTimer.Add_Tick({
      if (-not $script:refreshHandle -or -not $script:refreshHandle.IsCompleted) { return }
      $script:refreshPollTimer.Stop()
      $rows = @()
      try { $rows = @($script:refreshPS.EndInvoke($script:refreshHandle)) } catch {}
      try { $script:refreshPS.Dispose() } catch {}
      $script:refreshPS = $null; $script:refreshHandle = $null; $script:refreshBusy = $false
      # EndInvoke 可能多包一层数组，摊平
      $flat = @()
      foreach ($r in $rows) { if ($r -is [System.Array]) { $flat += @($r) } else { $flat += $r } }
      Apply-ProcessData $flat $script:refreshForce
      $cb = $script:refreshCallback; $script:refreshCallback = $null
      if ($cb) { try { & $cb $script:lastRunningCount } catch {} }
      if ($script:refreshPendingForce -or $script:refreshPendingCallback) {
        $pf = $script:refreshPendingForce; $pc = $script:refreshPendingCallback
        $script:refreshPendingForce = $false; $script:refreshPendingCallback = $null
        Refresh-Status $pf $pc
      }
    })
  }
  $script:refreshPollTimer.Start()
}
function Update-RunningPanel($running, $force) {
  if (-not $script:groupPanels -or -not $script:groupPanels.Contains('运行中')) { return }
  # 只在名单真的变了才重画；内存数字变化不触发重画，避免卡顿
  $sig = ($running | ForEach-Object { "$($_.process):$($_.count):$($_.hasWindow)" }) -join '|'
  if ($script:groupHeaders.Contains('运行中')) {
    $headText = "● 运行中 $($running.Count)"
    if ($script:groupHeaders['运行中'].Text -ne $headText) { $script:groupHeaders['运行中'].Text = $headText }
  }
  if ($sig -eq $script:runningSignature) { return }
  $script:runningSignature = $sig
  if (-not $script:runningBtnFont) {
    $script:runningBtnFont = New-Object System.Drawing.Font('Microsoft YaHei UI', 12, [System.Drawing.FontStyle]::Bold)
    $script:runningLblFont = New-Object System.Drawing.Font('Microsoft YaHei UI', 10)
  }
  $panel = $script:groupPanels['运行中']
  $panel.AutoScroll = $true
  $panel.SuspendLayout()
  try {
    foreach ($c in @($panel.Controls)) { $c.Dispose() }
    $panel.Controls.Clear()
    $rows = [math]::Max(1, [math]::Ceiling($running.Count/3))
    $newH = [math]::Min($rows * 76, 228)
    if ($panel.Height -ne $newH) { $panel.Size = New-Object System.Drawing.Size($script:contentW, $newH) }
    $script:groupHeights['运行中'] = $newH
    $rbw = [int](($script:contentW-50)/3)
    for ($i=0; $i -lt $running.Count; $i++) {
      $item = $running[$i]
      $col = $i % 3; $row = [math]::Floor($i/3)
      $bx = $col*($rbw+16); $by = $row*76
      $btn = New-Object System.Windows.Forms.Button
      $btn.Text = $item.display
      $btn.AutoEllipsis = $true
      $btn.Size = New-Object System.Drawing.Size($rbw,48)
      $btn.Location = New-Object System.Drawing.Point($bx,$by)
      if ($item.hasWindow) {
        $btn.BackColor = [System.Drawing.Color]::FromArgb(24,80,52)
        $btn.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(80,230,140)
      } else {
        $btn.BackColor = [System.Drawing.Color]::FromArgb(34,42,70)
        $btn.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(90,105,150)
      }
      $btn.ForeColor = [System.Drawing.Color]::White
      $btn.FlatStyle = 'Flat'
      $btn.FlatAppearance.BorderSize = 2
      $btn.Font = $script:runningBtnFont
      # 图标懒加载：先出按钮，图标排队一个个补，不堵界面
      $btn.TextAlign = 'MiddleCenter'
      if ($item.isSelf) { Queue-ButtonIcon $btn '__self__' (Join-Path $scriptDir '蛋抱直播工作台.ico') }
      elseif ($item.hasWindow -and $item.path) { Queue-ButtonIcon $btn $item.process $item.path }
      if ($item.isSelf) {
        $btn.Tag = '蛋抱工作台'
        $openAction = { param($sender) Start-AppByName '蛋抱工作台' $false | Out-Null }
        Register-ClickBehavior $btn { param($sender) Get-AppInfo $sender } $openAction
        Add-AppContextMenu $btn
      } else {
        $btn.Tag = @{ kind='proc'; display=$item.display; process=$item.process }
        $openAction = { param($sender) Open-RunningItem $sender }
        Register-ClickBehavior $btn { param($sender) Get-RunningInfo $sender } $openAction
        Add-RunningContextMenu $btn
      }
      $panel.Controls.Add($btn)
      $dot = New-Object System.Windows.Forms.Label
      if ($item.isSelf) { $dot.Text = '● 运行中（工作台自己）' }
      elseif ($item.hasWindow) { $dot.Text = "● 有窗口 · $($item.count)个进程" }
      else { $dot.Text = "● 后台 · $($item.count)个进程" }
      $dot.Location = New-Object System.Drawing.Point(($bx+6), ($by+51))
      $dot.AutoSize = $true
      $dot.Font = $script:runningLblFont
      $dot.ForeColor = if ($item.hasWindow) { [System.Drawing.Color]::FromArgb(80,230,140) } else { [System.Drawing.Color]::FromArgb(150,170,210) }
      $panel.Controls.Add($dot)
    }
  } finally {
    $panel.ResumeLayout($false)
  }
  if ($script:expandedGroup -eq '运行中') { Update-GroupLayout }
}

# 单击看信息 / 双击打开：单击先等350毫秒，确认不是双击才弹信息窗
$script:pendingClick = $null
$script:singleClickTimer = New-Object System.Windows.Forms.Timer
$script:singleClickTimer.Interval = 350
$script:singleClickTimer.Add_Tick({
  $script:singleClickTimer.Stop()
  $pending = $script:pendingClick
  $script:pendingClick = $null
  if ($pending) { Show-ButtonInfo $pending.sender $pending.infoProvider $pending.openAction }
})
function Show-ButtonInfo($sender, $infoProvider, $openAction) {
  $info = & $infoProvider $sender
  # 没装的软件单击也直接下载安装，不弹信息窗、不跳登录页
  if ($info.notInstalled) { & $openAction $sender; return }
  $dlg = New-Object System.Windows.Forms.Form
  $dlg.Text = $info.title
  $dlg.Size = New-Object System.Drawing.Size(560, 340)
  $dlg.StartPosition = 'CenterScreen'
  $dlg.BackColor = [System.Drawing.Color]::FromArgb(18,22,38)
  $dlg.ForeColor = [System.Drawing.Color]::White
  $dlg.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 11)
  $dlg.TopMost = $true
  try {
    $icoPath = Join-Path $scriptDir '蛋抱直播工作台.ico'
    if (Test-Path $icoPath) { $dlg.Icon = New-Object System.Drawing.Icon($icoPath) }
  } catch {}
  $lbl = New-Object System.Windows.Forms.Label
  $lbl.Text = $info.text
  $lbl.Location = New-Object System.Drawing.Point(20,18)
  $lbl.Size = New-Object System.Drawing.Size(505,190)
  $dlg.Controls.Add($lbl)
  $openBtn = New-Object System.Windows.Forms.Button
  $openBtn.Text = '打开'
  $openBtn.Size = New-Object System.Drawing.Size(150,46)
  $openBtn.Location = New-Object System.Drawing.Point(20,232)
  $openBtn.BackColor = [System.Drawing.Color]::FromArgb(200,60,80)
  $openBtn.ForeColor = [System.Drawing.Color]::White
  $openBtn.FlatStyle = 'Flat'
  $openBtn.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 13, [System.Drawing.FontStyle]::Bold)
  $openBtn.Tag = @{ sender=$sender; action=$openAction }
  $openBtn.Add_Click({
    param($s2,$e2)
    $ctx = $s2.Tag
    $s2.FindForm().Close()
    & $ctx.action $ctx.sender
  })
  $dlg.Controls.Add($openBtn)
  if ($info.url) {
    $urlBtn = New-Object System.Windows.Forms.Button
    $urlBtn.Text = '打开官网'
    $urlBtn.Size = New-Object System.Drawing.Size(150,46)
    $urlBtn.Location = New-Object System.Drawing.Point(190,232)
    $urlBtn.BackColor = [System.Drawing.Color]::FromArgb(58,70,120)
    $urlBtn.ForeColor = [System.Drawing.Color]::White
    $urlBtn.FlatStyle = 'Flat'
    $urlBtn.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 13, [System.Drawing.FontStyle]::Bold)
    $urlBtn.Tag = $info.url
    $urlBtn.Add_Click({ param($s2,$e2) try { Start-Process $s2.Tag } catch {} })
    $dlg.Controls.Add($urlBtn)
  }
  $closeBtn = New-Object System.Windows.Forms.Button
  $closeBtn.Text = '关闭'
  $closeBtn.Size = New-Object System.Drawing.Size(130,46)
  $closeBtn.Location = New-Object System.Drawing.Point(380,232)
  $closeBtn.BackColor = [System.Drawing.Color]::FromArgb(58,70,120)
  $closeBtn.ForeColor = [System.Drawing.Color]::White
  $closeBtn.FlatStyle = 'Flat'
  $closeBtn.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 13, [System.Drawing.FontStyle]::Bold)
  $closeBtn.Add_Click({ param($s2,$e2) $s2.FindForm().Close() })
  $dlg.Controls.Add($closeBtn)
  [void]$dlg.ShowDialog($form)
}
function Register-ClickBehavior($btn, $infoProvider, $openAction, $direct) {
  $btn.Tag = @{ origTag=$btn.Tag; infoProvider=$infoProvider; openAction=$openAction; direct=[bool]$direct; lastDirect=[datetime]::MinValue }
  $btn.Add_MouseDown({
    param($sender,$e)
    if ($e.Button -ne [System.Windows.Forms.MouseButtons]::Left) { return }
    $ctx = $sender.Tag
    if ([System.Windows.Forms.Control]::ModifierKeys -band [System.Windows.Forms.Keys]::Shift) {
      $script:singleClickTimer.Stop(); $script:pendingClick = $null
      & $ctx.openAction $sender
      return
    }
    if ($ctx.direct) {
      # 功能按钮：单击直接执行；双击的第二下在600毫秒内忽略，避免执行两次
      if (((Get-Date) - $ctx.lastDirect).TotalMilliseconds -lt 600) { return }
      $ctx.lastDirect = Get-Date
      $script:singleClickTimer.Stop(); $script:pendingClick = $null
      & $ctx.openAction $sender
      return
    }
    if ($e.Clicks -ge 2) {
      $script:singleClickTimer.Stop(); $script:pendingClick = $null
      & $ctx.openAction $sender
    } elseif ($e.Clicks -eq 1) {
      $script:pendingClick = @{ sender=$sender; infoProvider=$ctx.infoProvider; openAction=$ctx.openAction }
      $script:singleClickTimer.Stop(); $script:singleClickTimer.Start()
    }
  })
  # 键盘回车/空格触发的 Click（不是鼠标）直接打开
  $btn.Add_Click({
    param($sender,$e)
    if ($e -isnot [System.Windows.Forms.MouseEventArgs]) {
      $ctx = $sender.Tag
      & $ctx.openAction $sender
    }
  })
}
# 右键菜单：运行中两个选择「关闭窗口」「关闭程序」，未运行只留「打开程序」
function Stop-AppProcesses($app) {
  if (-not $app.process) { return $false }
  $procs = @(Get-Process -Name $app.process -ErrorAction SilentlyContinue)
  foreach ($p in $procs) {
    try { Stop-Process -Id $p.Id -Force -ErrorAction Stop } catch {}
  }
  for ($i=0; $i -lt 10; $i++) {
    if (-not (Test-Running $app.process)) { break }
    Start-Sleep -Milliseconds 300
  }
  return (-not (Test-Running $app.process))
}
function Close-AppByName($name) {
  if ($name -eq '蛋抱工作台') {
    $ans = [System.Windows.Forms.MessageBox]::Show("确定关闭蛋抱工作台吗？`r`n关掉后工作台就退出了，其他软件不受影响。", '关闭程序', 'YesNo', 'Warning')
    if ($ans -eq [System.Windows.Forms.DialogResult]::Yes) { $form.Close() }
    return
  }
  $app = $config.apps | Where-Object { $_.name -eq $name } | Select-Object -First 1
  if ($null -eq $app) { return }
  if (-not $app.process) {
    [System.Windows.Forms.MessageBox]::Show("$name 没有可关闭的程序进程。", '关闭程序', 'OK', 'Information') | Out-Null
    return
  }
  if (-not (Test-Running $app.process)) { Refresh-Status $true; return }
  $ans = [System.Windows.Forms.MessageBox]::Show("确定关闭 $name 吗？`r`n像任务管理器结束任务一样直接关，没保存的内容可能丢。", '关闭程序', 'YesNo', 'Warning')
  if ($ans -ne [System.Windows.Forms.DialogResult]::Yes) { return }
  $ok = Stop-AppProcesses $app
  Refresh-Status $true
  if (-not $ok) {
    [System.Windows.Forms.MessageBox]::Show("$name 还没关掉，可能需要管理员权限。`r`n可以到任务管理器里结束它。", '关闭程序', 'OK', 'Warning') | Out-Null
  }
}
function Close-AppWindowByName($name) {
  if ($name -eq '蛋抱工作台') {
    $ans = [System.Windows.Forms.MessageBox]::Show("确定关闭工作台窗口吗？`r`n只收起窗口，工作台还在后台运行，点任务栏图标就能回来。", '关闭窗口', 'YesNo', 'Question')
    if ($ans -eq [System.Windows.Forms.DialogResult]::Yes) { $form.WindowState = 'Minimized' }
    return
  }
  $app = $config.apps | Where-Object { $_.name -eq $name } | Select-Object -First 1
  if ($null -eq $app) { return }
  if (-not $app.process) {
    [System.Windows.Forms.MessageBox]::Show("$name 没有可关闭的窗口。", '关闭窗口', 'OK', 'Information') | Out-Null
    return
  }
  $procs = @(Get-Process -Name $app.process -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 })
  if ($procs.Count -eq 0) {
    [System.Windows.Forms.MessageBox]::Show("没找到 $name 的窗口，它可能已经在后台运行。`r`n想彻底关掉，右键选「关闭程序」。", '关闭窗口', 'OK', 'Information') | Out-Null
    Refresh-Status $true
    return
  }
  $ans = [System.Windows.Forms.MessageBox]::Show("确定关闭 $name 的窗口吗？`r`n只关窗口，程序可能还在后台运行。", '关闭窗口', 'YesNo', 'Question')
  if ($ans -ne [System.Windows.Forms.DialogResult]::Yes) { return }
  foreach ($p in $procs) {
    try { [void]$p.CloseMainWindow() } catch {}
  }
  Start-Sleep -Milliseconds 800
  Refresh-Status $true
}
function Add-AppContextMenu($btn) {
  $btn.Add_MouseDown({
    param($sender,$e)
    if ($e.Button -ne [System.Windows.Forms.MouseButtons]::Right) { return }
    $script:singleClickTimer.Stop(); $script:pendingClick = $null
    $name = $sender.Tag.origTag
    $menu = New-Object System.Windows.Forms.ContextMenuStrip
    $menu.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 13)
    if ($name -eq '蛋抱工作台') {
      $closeWinItem = $menu.Items.Add('关闭窗口')
      $closeWinItem.Tag = $name
      $closeWinItem.Add_Click({ Close-AppWindowByName $this.Tag })
      $closeItem = $menu.Items.Add('关闭程序')
      $closeItem.Tag = $name
      $closeItem.Add_Click({ Close-AppByName $this.Tag })
      $menu.Show($sender, $e.Location)
      return
    }
    $app = $config.apps | Where-Object { $_.name -eq $name } | Select-Object -First 1
    if ($null -eq $app) { return }
    if (Test-Running $app.process) {
      $closeWinItem = $menu.Items.Add('关闭窗口')
      $closeWinItem.Tag = $name
      $closeWinItem.Add_Click({ Close-AppWindowByName $this.Tag })
      $closeItem = $menu.Items.Add('关闭程序')
      $closeItem.Tag = $name
      $closeItem.Add_Click({ Close-AppByName $this.Tag })
    } else {
      $openItem = $menu.Items.Add('打开程序（没装直接下载安装）')
      $openItem.Tag = $name
      $openItem.Add_Click({
        Start-AppByName $this.Tag $false | Out-Null
        Start-Sleep -Milliseconds 800
        Refresh-Status $true
      })
      $pageUrl = ''
      if ($app.PSObject.Properties['downloadPage'] -and $app.downloadPage) { $pageUrl = $app.downloadPage }
      elseif ($app.PSObject.Properties['url']) { $pageUrl = $app.url }
      if ($pageUrl) {
        $urlItem = $menu.Items.Add('打开官网下载页')
        $urlItem.Tag = $pageUrl
        $urlItem.Add_Click({ try { Start-Process $this.Tag } catch {} })
      }
    }
    $menu.Show($sender, $e.Location)
  })
}
function Get-RunningInfo($sender) {
  $item = $sender.Tag.origTag
  $procs = @(Get-Process -Name $item.process -ErrorAction SilentlyContinue | Where-Object { $_.Id -ne $PID })
  $mem = [int64]0; $title = ''; $path = ''; $hasWin = $false
  foreach ($p in $procs) {
    try { $mem += [int64]$p.WorkingSet64 } catch {}
    try {
      if ($p.MainWindowHandle -ne 0) {
        $hasWin = $true
        if (-not $title -and $p.MainWindowTitle) { $title = $p.MainWindowTitle }
      }
      if (-not $path) { try { if ($p.Path) { $path = $p.Path } } catch {} }
    } catch {}
  }
  $memText = if ($mem -ge 1GB) { ('{0:N2} GB' -f ($mem/1GB)) } else { ('{0:N0} MB' -f ($mem/1MB)) }
  $winText = if ($hasWin) { '有窗口' } else { '后台运行，没有窗口' }
  $protText = ''
  if (Is-ProtectedProcess $item.process) { $protText = "`r`n这是系统关键进程，不能在这里关闭，关了电脑可能出问题。" }
  if (-not $title) { $title = '无' }
  if (-not $path) { $path = '读不到（系统进程常见）' }
  $text = "程序：$($item.display)`r`n进程名：$($item.process)`r`n状态：运行中（$winText）`r`n同名进程：$($procs.Count) 个，已合并显示`r`n占用内存：约 $memText`r`n窗口标题：$title`r`n程序路径：$path$protText`r`n`r`n双击按钮把它的窗口带到前面。`r`n右键按钮：关闭窗口只关窗口、程序可后台；关闭程序彻底结束，关前会确认。"
  return @{ title="$($item.display) - 信息"; text=$text; url='' }
}
function Open-RunningItem($sender) {
  $item = $sender.Tag.origTag
  $app = $config.apps | Where-Object { $_.process -and $_.process.ToLower() -eq $item.process.ToLower() } | Select-Object -First 1
  $procs = @(Get-Process -Name $item.process -ErrorAction SilentlyContinue | Where-Object { $_.Id -ne $PID -and $_.MainWindowHandle -ne 0 })
  if ($procs.Count -gt 0) {
    try {
      [WinPos]::ShowWindow($procs[0].MainWindowHandle, 9) | Out-Null
      [WinPos]::SetForegroundWindow($procs[0].MainWindowHandle) | Out-Null
      return
    } catch {}
  }
  if ($app) { Start-AppByName $app.name $false | Out-Null; return }
  [System.Windows.Forms.MessageBox]::Show("$($item.display) 在后台运行，没有窗口可以带到前面。`r`n想关掉它，右键选「关闭程序」。", '运行中', 'OK', 'Information') | Out-Null
}
function Close-RunningWindow($item) {
  if (Is-ProtectedProcess $item.process) {
    [System.Windows.Forms.MessageBox]::Show("$($item.display) 是系统关键进程，不能在这里关闭。`r`n关了电脑可能出问题。", '关闭窗口', 'OK', 'Warning') | Out-Null
    return
  }
  $procs = @(Get-Process -Name $item.process -ErrorAction SilentlyContinue | Where-Object { $_.Id -ne $PID -and $_.MainWindowHandle -ne 0 })
  if ($procs.Count -eq 0) {
    [System.Windows.Forms.MessageBox]::Show("没找到 $($item.display) 的窗口，它可能已经在后台运行。`r`n想彻底关掉，右键选「关闭程序」。", '关闭窗口', 'OK', 'Information') | Out-Null
    Refresh-Status
    return
  }
  $ans = [System.Windows.Forms.MessageBox]::Show("确定关闭 $($item.display) 的窗口吗？`r`n只关窗口，程序可能还在后台运行。", '关闭窗口', 'YesNo', 'Question')
  if ($ans -ne [System.Windows.Forms.DialogResult]::Yes) { return }
  foreach ($p in $procs) { try { [void]$p.CloseMainWindow() } catch {} }
  Start-Sleep -Milliseconds 800
  Refresh-Status
}
function Close-RunningProgram($item) {
  if (Is-ProtectedProcess $item.process) {
    [System.Windows.Forms.MessageBox]::Show("$($item.display) 是系统关键进程，不能在这里关闭。`r`n关了电脑可能出问题。", '关闭程序', 'OK', 'Warning') | Out-Null
    return
  }
  $procs = @(Get-Process -Name $item.process -ErrorAction SilentlyContinue | Where-Object { $_.Id -ne $PID })
  if ($procs.Count -eq 0) { Refresh-Status; return }
  $ans = [System.Windows.Forms.MessageBox]::Show("确定关闭 $($item.display) 吗？`r`n同名 $($procs.Count) 个进程会一起关，像任务管理器结束任务一样直接关，没保存的内容可能丢。", '关闭程序', 'YesNo', 'Warning')
  if ($ans -ne [System.Windows.Forms.DialogResult]::Yes) { return }
  foreach ($p in $procs) { try { Stop-Process -Id $p.Id -Force -ErrorAction Stop } catch {} }
  for ($i=0; $i -lt 5; $i++) {
    if (@(Get-Process -Name $item.process -ErrorAction SilentlyContinue | Where-Object { $_.Id -ne $PID }).Count -eq 0) { break }
    Start-Sleep -Milliseconds 300
  }
  Refresh-Status
  if (@(Get-Process -Name $item.process -ErrorAction SilentlyContinue | Where-Object { $_.Id -ne $PID }).Count -gt 0) {
    [System.Windows.Forms.MessageBox]::Show("$($item.display) 还没关掉，可能需要管理员权限。`r`n可以到任务管理器里结束它。", '关闭程序', 'OK', 'Warning') | Out-Null
  }
}
function Add-RunningContextMenu($btn) {
  $btn.Add_MouseDown({
    param($sender,$e)
    if ($e.Button -ne [System.Windows.Forms.MouseButtons]::Right) { return }
    $script:singleClickTimer.Stop(); $script:pendingClick = $null
    $item = $sender.Tag.origTag
    $menu = New-Object System.Windows.Forms.ContextMenuStrip
    $menu.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 13)
    $closeWinItem = $menu.Items.Add('关闭窗口')
    $closeWinItem.Tag = $item
    $closeWinItem.Add_Click({ Close-RunningWindow $this.Tag })
    $closeItem = $menu.Items.Add('关闭程序')
    $closeItem.Tag = $item
    $closeItem.Add_Click({ Close-RunningProgram $this.Tag })
    $menu.Show($sender, $e.Location)
  })
}
function Get-AppInfo($sender) {
  $name = $sender.Tag.origTag
  if ($name -eq '蛋抱工作台') {
    $text = "软件：蛋抱工作台（就是这个工作台自己）`r`n状态：已打开（运行中）`r`n所在文件夹：$scriptDir`r`n`r`n双击按钮把工作台带到前面。`r`n右键按钮：关闭窗口只收起窗口、工作台还在后台；关闭程序彻底退出工作台，关前会确认。"
    return @{ title='蛋抱工作台 - 信息'; text=$text; url='' }
  }
  $app = $config.apps | Where-Object { $_.name -eq $name } | Select-Object -First 1
  $url = ''
  if ($app -and $app.PSObject.Properties['downloadPage'] -and $app.downloadPage) { $url = $app.downloadPage }
  elseif ($app -and $app.PSObject.Properties['url']) { $url = $app.url }
  $pathText = '未找到'
  $stateText = '未安装'
  if ($app.path -like 'http*') {
    $stateText = '网页版'
    $pathText = $app.path
  } elseif ($app.path -and (Test-Path $app.path)) {
    $stateText = '已安装'
    $pathText = $app.path
  } elseif (Get-Command Find-AppPath -ErrorAction SilentlyContinue) {
    $found = Find-AppPath $app
    if ($found) { $stateText = '已安装'; $pathText = $found }
  }
  $runText = '未运行'
  if (Test-Running $app.process) { $runText = '运行中' }
  $urlText = $url
  if (-not $urlText) { $urlText = '未填写' }
  $text = "软件：$name`r`n状态：$stateText（$runText）`r`n程序路径：$pathText`r`n下载网址：$urlText`r`n`r`n点「打开」打开软件，双击按钮也可以直接打开。没装的软件单击或双击直接下载安装包到本地并打开安装。`r`n右键按钮：运行中可选关闭窗口或关闭程序；没运行可打开、没装直接下载，也可打开官网下载页。`r`n路径不对时按住 Shift 单击重新选。"
  return @{ title="$name - 信息"; text=$text; url=$url; notInstalled=($stateText -eq '未安装') }
}

function Select-AppPath($app) {
  $dlg = New-Object System.Windows.Forms.OpenFileDialog
  $dlg.Title = "选择 $($app.name) 的程序或快捷方式"
  $dlg.Filter = '程序/快捷方式/工程 (*.exe;*.lnk;*.song)|*.exe;*.lnk;*.song|所有文件 (*.*)|*.*'
  if ($dlg.ShowDialog() -eq 'OK') {
    $app.path = $dlg.FileName
    Save-Config $config
    return $true
  }
  return $false
}
# 自动在桌面/开始菜单/常见安装目录查找软件
$findPatterns = @{
  'OBS' = @('OBS Studio.lnk','obs64.exe')
  '快手直播伴侣' = @('快手直播伴侣.lnk','快手直播伴侣.exe')
  'Studio声卡' = @('直播效果*.song','*.song')
  '酷狗音乐' = @('酷狗音乐.lnk','KuGou.exe')
  '小红花音效助手' = @('小红花音效助手.lnk','小红花音效助手.exe')
  '微信' = @('微信.lnk','Weixin.exe','WeChat.exe')
  '直播伴侣' = @('直播伴侣.lnk','直播伴侣.exe')
  '快手' = @('快手.lnk','快手.exe')
  '抖音' = @('抖音.lnk','douyin.exe')
  '剪映专业版' = @('剪映专业版.lnk','JianyingPro.exe')
  'AIRumo' = @('AIRumo.lnk','airumo.exe')
  'WorkBuddy' = @('WorkBuddy.lnk','WorkBuddy*.exe')
  'Codex汉化' = @('Codex汉化.lnk','Codex*.lnk')
  'ChatGPT' = @('ChatGPT.lnk','ChatGPT.exe')
  'Claude' = @('Claude.lnk','Claude.exe')
  'Gemini' = @('Gemini.lnk','Gemini.exe')
  '豆包' = @('豆包.lnk','Doubao.exe','豆包.exe')
  '即梦' = @('即梦AI.lnk','即梦.lnk','即梦AI.exe','jmai.exe')
  'CC Switch' = @('CC Switch.lnk','cc-switch.exe','CC Switch.exe')
  '汽水音乐' = @('汽水音乐.lnk','汽水音乐.exe')
  'QQ' = @('QQ.lnk','QQ.exe')
  'NVIDIA App' = @('NVIDIA App.lnk','NVIDIA App.exe')
  'Wink' = @('Wink.lnk','Wink.exe')
  '向日葵' = @('向日葵远程控制.lnk','SunloginClient.exe','向日葵*.lnk')
  'Steam' = @('Steam.lnk','Steam.exe')
  '小红书' = @('小红书.lnk','小红书.exe')
  'ToDesk' = @('ToDesk.lnk','ToDesk.exe')
  '美图秀秀' = @('美图秀秀.lnk','美图秀秀.exe','MTXX.exe')
  '百度网盘' = @('百度网盘.lnk','BaiduNetdisk.exe')
  '驱动总裁' = @('驱动总裁.lnk','驱动总裁.exe','DrvCeo*.exe')
  'Marvis' = @('Marvis.lnk','Marvis.exe')
  '像素蛋糕' = @('像素蛋糕.lnk','像素蛋糕.exe','PixCake*.exe')
  '像素吐司' = @('像素吐司.lnk','像素吐司.exe')
  'WPS' = @('WPS Office.lnk','WPS.lnk','wps.exe')
  '哔哩哔哩' = @('哔哩哔哩.lnk','哔哩哔哩.exe','bilibili.exe')
  'SakuraCat' = @('SakuraCat.lnk','SakuraCat.exe','com.sakuracat.app.exe')
  'Muse' = @('Muse.lnk','Muse.exe')
}
function Find-AppPath($app) {
  $patterns = $findPatterns[$app.name]
  if (-not $patterns) { return $null }
  $roots = @(
    [Environment]::GetFolderPath('Desktop'),
    'C:\Users\Public\Desktop',
    (Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs'),
    'C:\ProgramData\Microsoft\Windows\Start Menu\Programs',
    (Join-Path $env:LOCALAPPDATA 'Programs'),
    'C:\Program Files',
    'C:\Program Files (x86)',
    $scriptDir,
    'C:\Program Files\NVIDIA Corporation\NVIDIA App\CEF',
    'D:\'
  )
  foreach ($root in $roots) {
    if (-not $root -or -not (Test-Path $root)) { continue }
    foreach ($pat in $patterns) {
      $hit = Get-ChildItem $root -Filter $pat -Recurse -Depth 3 -File -ErrorAction SilentlyContinue | Select-Object -First 1
      if ($hit) { return $hit.FullName }
    }
  }
  return $null
}

function Show-ChoiceDialog($title, $msg, $btnOpenText, $btnDownloadText) {
  # 三个选项弹窗：打开官网（只打开不下载）/ 下载安装 / 取消，返回 open/download/cancel
  $script:choiceResult = 'cancel'
  $dlg = New-Object System.Windows.Forms.Form
  $dlg.Text = $title
  $dlg.Size = New-Object System.Drawing.Size(460, 230)
  $dlg.StartPosition = 'CenterScreen'
  $dlg.FormBorderStyle = 'FixedDialog'
  $dlg.MaximizeBox = $false
  $dlg.MinimizeBox = $false
  $dlg.TopMost = $true
  try {
    $icoPath = Join-Path $scriptDir '蛋抱直播工作台.ico'
    if (Test-Path $icoPath) { $dlg.Icon = New-Object System.Drawing.Icon($icoPath) }
  } catch {}
  $lbl = New-Object System.Windows.Forms.Label
  $lbl.Text = $msg
  $lbl.Location = New-Object System.Drawing.Point(20, 18)
  $lbl.Size = New-Object System.Drawing.Size(405, 95)
  $dlg.Controls.Add($lbl)
  $mkBtn = {
    param($text, $x, $result)
    $b = New-Object System.Windows.Forms.Button
    $b.Text = $text
    $b.Location = New-Object System.Drawing.Point($x, 128)
    $b.Size = New-Object System.Drawing.Size(125, 42)
    $b.Tag = $result
    $b.Add_Click({ $script:choiceResult = $this.Tag; $this.FindForm().Close() })
    $dlg.Controls.Add($b)
  }
  & $mkBtn $btnOpenText 20 'open'
  & $mkBtn $btnDownloadText 160 'download'
  & $mkBtn '取消' 300 'cancel'
  [void]$dlg.ShowDialog()
  return $script:choiceResult
}
function Show-NotInstalled($app) {
  # 没装：直接下载安装包到本地，下完自动打开安装；不跳登录页、不弹三选项
  # 有直链(downloadUrl)直接下；没有直链打开官方下载页（不是登录页），在页面点下载
  $page = ''
  if ($app.PSObject.Properties['downloadPage'] -and $app.downloadPage) { $page = $app.downloadPage }
  elseif ($app.PSObject.Properties['url']) { $page = $app.url }
  $dlUrl = ''
  if ($app.PSObject.Properties['downloadUrl']) { $dlUrl = $app.downloadUrl }
  if ($dlUrl) {
    if (Test-Path 'D:\') { $saveDir = 'D:\软件安装包' }
    else { $saveDir = Join-Path $scriptDir '软件安装包' }
    try { New-Item -ItemType Directory -Path $saveDir -Force | Out-Null } catch {}
    $fileName = ''
    try { $fileName = [IO.Path]::GetFileName(([Uri]$dlUrl).AbsolutePath) } catch {}
    if (-not $fileName -or $fileName -notmatch '\.(exe|msi|zip)$') { $fileName = "$($app.name)_installer.exe" }
    $dest = Join-Path $saveDir $fileName
    try {
      if ($script:stepLabel) { $script:stepLabel.Text = "未安装 $($app.name)，正在下载安装包到 $saveDir …`r`n下完自动打开安装，请稍等。"; $form.Refresh() }
    } catch {}
    try {
      [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
      Invoke-WebRequest -Uri $dlUrl -UseBasicParsing -OutFile $dest -TimeoutSec 900
    } catch {
      if ($page) {
        try { Start-Process $page } catch {}
        [System.Windows.Forms.MessageBox]::Show("直接下载 $($app.name) 失败，已打开官方下载页。`r`n在页面里点下载，保存到本地后双击安装。", '未安装', 'OK', 'Warning') | Out-Null
        return '未安装，直接下载失败，已打开官方下载页'
      }
      [System.Windows.Forms.MessageBox]::Show("下载 $($app.name) 失败，请检查网络再点一次。", '未安装', 'OK', 'Error') | Out-Null
      return '未安装，下载失败'
    }
    # 验一下下到的是真安装包，不是登录页网页
    $okFile = $false
    try {
      $fi = Get-Item $dest
      if ($fi.Length -gt 100KB) {
        $fs = [IO.File]::OpenRead($dest); $buf = New-Object byte[] 2; [void]$fs.Read($buf,0,2); $fs.Close()
        if (($buf[0] -eq 0x4D -and $buf[1] -eq 0x5A) -or ($buf[0] -eq 0x50 -and $buf[1] -eq 0x4B) -or ($buf[0] -eq 0xD0 -and $buf[1] -eq 0xCF)) { $okFile = $true }
      }
    } catch {}
    if (-not $okFile) {
      if ($page) {
        try { Start-Process $page } catch {}
        [System.Windows.Forms.MessageBox]::Show("下载到的不是 $($app.name) 安装包，没敢运行。`r`n已打开官方下载页，在页面里点下载，保存到本地后双击安装。", '未安装', 'OK', 'Warning') | Out-Null
        return '未安装，下载内容不对，已打开官方下载页'
      }
      return '未安装，下载内容不对'
    }
    try {
      if ($dest -match '\.zip$') { Start-Process explorer.exe $saveDir } else { Start-Process $dest }
      try { if ($script:stepLabel) { $script:stepLabel.Text = "$($app.name) 安装包已下载到 $dest`r`n已打开安装，装完点按钮就能打开软件。" } } catch {}
      return "未安装，安装包已下载到 $dest 并打开安装"
    } catch { return "安装包已下载到 $dest，但没能自动打开，请到 $saveDir 双击安装" }
  }
  if ($page) {
    try {
      Start-Process $page
      try { if ($script:stepLabel) { $script:stepLabel.Text = "未安装 $($app.name)，已打开官方下载页。`r`n在页面里点下载，保存到本地后双击安装。" } } catch {}
      return '未安装，已打开官方下载页'
    } catch { return "打开官方下载页失败：$($_.Exception.Message)" }
  }
  [System.Windows.Forms.MessageBox]::Show("未安装 $($app.name)，这台电脑可能没装这个软件，也没有官方下载地址。", '未安装', 'OK', 'Error') | Out-Null
  return '未安装'
}
function Start-AppByName($name, $skipIfRunning) {
  if ($name -eq '蛋抱工作台') {
    try { $form.WindowState = 'Normal'; $form.Show(); $form.Activate() } catch {}
    return '已打开'
  }
  $app = $config.apps | Where-Object { $_.name -eq $name } | Select-Object -First 1
  if ($null -eq $app) { return '没找到配置' }
  if ($skipIfRunning -and (Test-Running $app.process)) { return '已在运行，跳过' }
  if ($app.path -like 'http*') {
    try { Start-Process $app.path; return '已打开网页' } catch { return "打开失败：$($_.Exception.Message)" }
  }
  if (-not $app.path -or -not (Test-Path $app.path)) {
    $found = Find-AppPath $app
    if ($found) {
      $app.path = $found
      Save-Config $config
    } else {
      return (Show-NotInstalled $app)
    }
  }
  # 有免弹窗计划任务就走任务启动，不弹管理员弹窗
  $taskMap = @{ 'OBS'='Tuanbo-OBS'; '快手直播伴侣'='Tuanbo-KuaishouLive'; 'Studio声卡'='Tuanbo-StudioOne'; '酷狗音乐'='Tuanbo-KuGou'; '小红花音效助手'='Tuanbo-Xiaohonghua'; '微信'='Tuanbo-Weixin' }
  if ($taskMap.ContainsKey($name)) {
    $tn = $taskMap[$name]
    & schtasks.exe /query /tn $tn *> $null
    if ($LASTEXITCODE -eq 0) {
      & schtasks.exe /run /tn $tn *> $null
      if ($LASTEXITCODE -eq 0) { return '已启动（免弹窗）' }
    }
  }
  try {
    if ($app.args) {
      # 快捷方式带参数启动：解析出真实exe再带参数
      $target = $app.path
      if ($app.path -like '*.lnk') {
        $shell = New-Object -ComObject WScript.Shell
        $target = $shell.CreateShortcut($app.path).TargetPath
      }
      if ($target -and (Test-Path $target)) {
        Start-Process $target -ArgumentList $app.args -WorkingDirectory (Split-Path -Parent $target)
      } else {
        Start-Process $app.path
      }
    } else {
      Start-Process $app.path
    }
    return '已启动'
  } catch {
    return "启动失败：$($_.Exception.Message)"
  }
}


# 一键开播窗口排布：主屏工作区 3列x2行均匀分格，逐个放置，后开的在前面
try {
  Add-Type @"
using System;
using System.Runtime.InteropServices;
public static class WinPos {
  [DllImport("user32.dll", SetLastError=true)]
  public static extern bool SetWindowPos(IntPtr hWnd, IntPtr hWndInsertAfter, int X, int Y, int cx, int cy, uint uFlags);
  [DllImport("user32.dll")]
  public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
  [DllImport("user32.dll")]
  public static extern bool SetForegroundWindow(IntPtr hWnd);
}
"@
} catch {}
function Move-AppWindow($name, $slot) {
  $app = $config.apps | Where-Object { $_.name -eq $name } | Select-Object -First 1
  if ($null -eq $app -or -not $app.process) { return '未找到窗口，跳过排布' }
  $hwnd = [IntPtr]::Zero
  for ($try=0; $try -lt 16; $try++) {
    $procs = @(Get-Process -Name $app.process -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 })
    if ($procs.Count -gt 0) { $hwnd = $procs[0].MainWindowHandle; break }
    Start-Sleep -Milliseconds 500
  }
  if ($hwnd -eq [IntPtr]::Zero) { return '未找到窗口，跳过排布' }
  $wa = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
  $cols = 3; $rows = 2; $margin = 8
  $cellW = [math]::Floor($wa.Width / $cols)
  $cellH = [math]::Floor($wa.Height / $rows)
  $col = $slot % $cols; $row = [math]::Floor($slot / $cols)
  $x = $wa.X + $col*$cellW + $margin
  $y = $wa.Y + $row*$cellH + $margin
  $w = [math]::Max(480, $cellW - $margin*2)
  $h = [math]::Max(360, $cellH - $margin*2)
  try {
    [WinPos]::ShowWindow($hwnd, 9) | Out-Null
    $ok = [WinPos]::SetWindowPos($hwnd, [IntPtr]::Zero, $x, $y, $w, $h, 0x0040)
    if ($ok) { return "已排到第$($slot+1)格" } else { return '窗口排布失败' }
  } catch { return '窗口排布失败' }
}

$bigOpenAction = {
  $bigBtn.Enabled = $false
  $steps = @(
    @{ label='1/7 OBS（带虚拟摄像头）'; name='OBS'; slot=0 },
    @{ label='2/7 虚拟摄像头'; name='__vcam' },
    @{ label='3/7 快手直播伴侣'; name='快手直播伴侣'; slot=1 },
    @{ label='4/7 Studio声卡'; name='Studio声卡'; slot=2 },
    @{ label='5/7 酷狗音乐'; name='酷狗音乐'; slot=3 },
    @{ label='6/7 小红花音效助手'; name='小红花音效助手'; slot=4 },
    @{ label='7/7 微信'; name='微信'; slot=5 }
  )
  $log = ''
  foreach ($s in $steps) {
    if ($s.name -eq '__vcam') {
      $result = '已随OBS参数启动（--startvirtualcam），在OBS里看虚拟摄像头是否亮起'
    } else {
      $result = Start-AppByName $s.name $true
      $result += '，' + (Move-AppWindow $s.name $s.slot)
    }
    $log += "$($s.label)：$result`r`n"
    $stepLabel.Text = $log
    $form.Refresh()
    Start-Sleep -Seconds 3
    Refresh-Status
  }
  $stepLabel.Text = $log + '全部完成。'
  $bigBtn.Enabled = $true
  Refresh-Status
}
Register-ClickBehavior $bigBtn { param($sender) return @{ title='一键开播 - 信息'; text="功能：按顺序启动直播软件`r`n顺序：OBS（带虚拟摄像头）→ 快手直播伴侣 → Studio声卡 → 酷狗音乐 → 小红花音效助手 → 微信`r`n已运行的自动跳过启动、只挪窗口，每步间隔约3秒。打开的软件均匀排在桌面3列2行格子里，后开的在前面。`r`n`r`n点「打开」开始一键开播，双击按钮也可以直接开始。"; url='' } } $bigOpenAction

# 按钮注册表：功能按钮先登记，最后按分类统一排版
$script:actionRegistry = @{}

function Add-AppButton($app, $x, $y, $bw, $bh) {
  $btn = New-Object System.Windows.Forms.Button
  $btn.Text = $app.name
  $btn.Size = New-Object System.Drawing.Size($bw,$bh)
  $btn.Location = New-Object System.Drawing.Point($x,$y)
  $btn.BackColor = [System.Drawing.Color]::FromArgb(38,48,82)
  $btn.ForeColor = [System.Drawing.Color]::White
  $btn.FlatStyle = 'Flat'
  if (-not $script:appBtnFont) { $script:appBtnFont = New-Object System.Drawing.Font('Microsoft YaHei UI', 13, [System.Drawing.FontStyle]::Bold) }
  $btn.Font = $script:appBtnFont
  $btn.Tag = $app.name
  $appOpenAction = {
    param($sender)
    $name = $sender.Tag.origTag
    if ([System.Windows.Forms.Control]::ModifierKeys -band [System.Windows.Forms.Keys]::Shift) {
      $a = $config.apps | Where-Object { $_.name -eq $name } | Select-Object -First 1
      if (Select-AppPath $a) { Start-AppByName $name $false | Out-Null }
    } else {
      Start-AppByName $name $false | Out-Null
    }
    Start-Sleep -Milliseconds 800
    Refresh-Status
  }
  Register-ClickBehavior $btn { param($sender) Get-AppInfo $sender } $appOpenAction
  Add-AppContextMenu $btn
  if ($script:currentPanel) { $script:currentPanel.Controls.Add($btn) } else { $form.Controls.Add($btn) }
  $appButtons[$app.name] = $btn
  $lbl = New-Object System.Windows.Forms.Label
  $lbl.Text = '○ 未运行'
  $lbl.Location = New-Object System.Drawing.Point(($x+6), ($y+$bh+4))
  $lbl.AutoSize = $true
  if ($script:currentPanel) { $script:currentPanel.Controls.Add($lbl) } else { $form.Controls.Add($lbl) }
  $statusLabels[$app.name] = $lbl
}

function Add-GroupedActionButton($text, $x, $y, $bw, $bh) {
  $reg = $script:actionRegistry[$text]
  if ($null -eq $reg) { return }
  $b = New-Object System.Windows.Forms.Button
  $b.Text = $text
  $b.Size = New-Object System.Drawing.Size($bw,$bh)
  $b.Location = New-Object System.Drawing.Point($x,$y)
  $b.BackColor = [System.Drawing.Color]::FromArgb(58,70,120)
  $b.ForeColor = [System.Drawing.Color]::White
  $b.FlatStyle = 'Flat'
  if (-not $script:actionBtnFont) { $script:actionBtnFont = New-Object System.Drawing.Font('Microsoft YaHei UI', 12, [System.Drawing.FontStyle]::Bold) }
  $b.Font = $script:actionBtnFont
  $b.Tag = $text
  $infoText = $reg.info
  $infoProvider = { param($sender) return @{ title="$($sender.Tag.origTag) - 信息"; text=$infoText; url='' } }.GetNewClosure()
  Register-ClickBehavior $b $infoProvider $reg.action $true
  if ($script:currentPanel) { $script:currentPanel.Controls.Add($b) } else { $form.Controls.Add($b) }
  return $b
}


function Add-ActionButton($text,$x,$y,$w,$action,$info) {
  if (-not $info) { $info = "功能：$text`r`n`r`n点「打开」执行，双击按钮也可以直接执行。" }
  $script:actionRegistry[$text] = @{ action=$action; info=$info }
  return $null
}

function Open-UsbDrive {
  $drives = @([System.IO.DriveInfo]::GetDrives() | Where-Object { $_.DriveType -eq 'Removable' -and $_.IsReady })
  if ($drives.Count -eq 0) {
    [System.Windows.Forms.MessageBox]::Show('未检测到U盘，请插入U盘。', '打开U盘', 'OK', 'Error') | Out-Null
    return
  }
  if ($drives.Count -eq 1) {
    Start-Process explorer.exe $drives[0].RootDirectory.FullName
    return
  }
  $dlg = New-Object System.Windows.Forms.Form
  $dlg.Text = '打开U盘 - 选择U盘'
  $dlg.Size = New-Object System.Drawing.Size(520, 420)
  $dlg.StartPosition = 'CenterScreen'
  $dlg.BackColor = [System.Drawing.Color]::FromArgb(18,22,38)
  $dlg.ForeColor = [System.Drawing.Color]::White
  $dlg.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 11)
  $dlg.TopMost = $true
  $lbl = New-Object System.Windows.Forms.Label
  $lbl.Text = "检测到 $($drives.Count) 个U盘，点一个打开："
  $lbl.Location = New-Object System.Drawing.Point(20,16)
  $lbl.AutoSize = $true
  $lbl.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 13, [System.Drawing.FontStyle]::Bold)
  $dlg.Controls.Add($lbl)
  $panel = New-Object System.Windows.Forms.FlowLayoutPanel
  $panel.Location = New-Object System.Drawing.Point(20,56)
  $panel.Size = New-Object System.Drawing.Size(460,300)
  $panel.FlowDirection = 'TopDown'
  $panel.WrapContents = $false
  $panel.AutoScroll = $true
  $dlg.Controls.Add($panel)
  foreach ($d in $drives) {
    $label = ''
    try { $label = $d.VolumeLabel } catch {}
    if (-not $label) { $label = '可移动磁盘' }
    $b = New-Object System.Windows.Forms.Button
    $b.Text = "$($d.Name) $label"
    $b.Size = New-Object System.Drawing.Size(440,56)
    $b.BackColor = [System.Drawing.Color]::FromArgb(38,48,82)
    $b.ForeColor = [System.Drawing.Color]::White
    $b.FlatStyle = 'Flat'
    $b.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 13, [System.Drawing.FontStyle]::Bold)
    $b.Tag = $d.RootDirectory.FullName
    $b.Add_Click({
      param($sender,$e)
      Start-Process explorer.exe $sender.Tag
      $sender.FindForm().Close()
    })
    $panel.Controls.Add($b)
  }
  [void]$dlg.ShowDialog($form)
}

Add-ActionButton '打开D盘' 24 0 160 { Start-Process explorer.exe 'D:\' } "功能：打开D盘`r`n路径：D:\`r`n`r`n点「打开」打开D盘，双击按钮也可以直接打开。" | Out-Null
Add-ActionButton '打开E盘' 198 0 160 { Start-Process explorer.exe 'E:\' } "功能：打开E盘`r`n路径：E:\`r`n`r`n点「打开」打开E盘，双击按钮也可以直接打开。" | Out-Null
Add-ActionButton '打开U盘' 372 0 160 { Open-UsbDrive } "功能：打开U盘`r`n插了一个直接打开，多个弹窗选，没插弹提示。`r`n`r`n点「打开」打开U盘，双击按钮也可以直接打开。" | Out-Null
Add-ActionButton '刷新运行状态' 800 0 140 {
  Refresh-Status $true { param($runningCount) [System.Windows.Forms.MessageBox]::Show("已刷新：$runningCount 个软件运行中。`r`n绿点=运行中，灰点=没开。`r`n想只看开着的，点顶部「运行中」分类。", '刷新运行状态') | Out-Null }
} "功能：重新检查每个软件开没开。`r`n绿点=运行中，灰点=没开。`r`n刷完会弹窗告诉你几个软件运行中。`r`n`r`n点「打开」刷新，双击按钮也可以直接刷新。" | Out-Null

function Show-SoundMenu($sender) {
  $menu = New-Object System.Windows.Forms.ContextMenuStrip
  $menu.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 12)
  $item1 = $menu.Items.Add('打开声音设置')
  $item1.Add_Click({ Start-Process 'ms-settings:sound' })
  $item2 = $menu.Items.Add('选择输出设备（在声音设置里选）')
  $item2.Add_Click({ Start-Process 'ms-settings:sound' })
  $item3 = $menu.Items.Add('音量合成器')
  $item3.Add_Click({ Start-Process 'sndvol.exe' })
  $item4 = $menu.Items.Add('声音控制面板（播放/录制设备）')
  $item4.Add_Click({ Start-Process 'rundll32.exe' -ArgumentList 'shell32.dll,Control_RunDLL mmsys.cpl' })
  [void]$menu.Items.Add((New-Object System.Windows.Forms.ToolStripSeparator))
  $item5 = $menu.Items.Add('声音疑难解答')
  $item5.Add_Click({ Start-Process 'msdt.exe' -ArgumentList '-id AudioPlaybackDiagnostic' })
  $menu.Show($sender, 0, $sender.Height)
}
Add-ActionButton '声音设置' 24 0 160 { param($sender) Show-SoundMenu $sender } "功能：声音设置菜单`r`n打开声音设置、选择输出设备、音量合成器、声音控制面板、声音疑难解答。`r`n`r`n点「打开」弹出菜单，双击按钮也可以直接弹出。" | Out-Null
function Show-CameraDialog {
  $script:camDlg = New-Object System.Windows.Forms.Form
  $script:camDlg.Text = '相机设置 - 检测相机'
  $script:camDlg.Size = New-Object System.Drawing.Size(600, 470)
  $script:camDlg.StartPosition = 'CenterScreen'
  $script:camDlg.BackColor = [System.Drawing.Color]::FromArgb(18,22,38)
  $script:camDlg.ForeColor = [System.Drawing.Color]::White
  $script:camDlg.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 11)
  $script:camDlg.TopMost = $true

  $script:camStatus = New-Object System.Windows.Forms.Label
  $script:camStatus.Text = '正在检测相机…'
  $script:camStatus.Location = New-Object System.Drawing.Point(20,16)
  $script:camStatus.Size = New-Object System.Drawing.Size(540,52)
  $script:camStatus.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 13, [System.Drawing.FontStyle]::Bold)
  $script:camDlg.Controls.Add($script:camStatus)

  $script:camPanel = New-Object System.Windows.Forms.FlowLayoutPanel
  $script:camPanel.Location = New-Object System.Drawing.Point(20,76)
  $script:camPanel.Size = New-Object System.Drawing.Size(540,272)
  $script:camPanel.FlowDirection = 'TopDown'
  $script:camPanel.WrapContents = $false
  $script:camPanel.AutoScroll = $true
  $script:camDlg.Controls.Add($script:camPanel)

  $reBtn = New-Object System.Windows.Forms.Button
  $reBtn.Text = '重新检测'
  $reBtn.Size = New-Object System.Drawing.Size(160,48)
  $reBtn.Location = New-Object System.Drawing.Point(20,364)
  $reBtn.BackColor = [System.Drawing.Color]::FromArgb(58,70,120)
  $reBtn.ForeColor = [System.Drawing.Color]::White
  $reBtn.FlatStyle = 'Flat'
  $reBtn.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 12, [System.Drawing.FontStyle]::Bold)
  $reBtn.Add_Click({ & $script:camRefresh })
  $script:camDlg.Controls.Add($reBtn)

  $closeBtn = New-Object System.Windows.Forms.Button
  $closeBtn.Text = '关闭'
  $closeBtn.Size = New-Object System.Drawing.Size(160,48)
  $closeBtn.Location = New-Object System.Drawing.Point(400,364)
  $closeBtn.BackColor = [System.Drawing.Color]::FromArgb(58,70,120)
  $closeBtn.ForeColor = [System.Drawing.Color]::White
  $closeBtn.FlatStyle = 'Flat'
  $closeBtn.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 12, [System.Drawing.FontStyle]::Bold)
  $closeBtn.Add_Click({ $script:camDlg.Close() })
  $script:camDlg.Controls.Add($closeBtn)

  $script:camRefresh = {
    $script:camStatus.Text = '正在检测相机…'
    $script:camPanel.Controls.Clear()
    $script:camDlg.Refresh()
    Start-Sleep -Milliseconds 300
    $cams = @(Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue | Where-Object {
      $_.FriendlyName -and $_.Status -eq 'OK' -and (
        $_.Class -in @('Camera','Image') -or
        $_.FriendlyName -match 'Sony|ILCE|A7M4|USB.*(Camera|Video)|Capture|采集|摄像头|相机'
      )
    } | Group-Object FriendlyName | ForEach-Object { $_.Group[0] })
    if ($cams.Count -eq 0) {
      $script:camStatus.Text = "未检测到相机，请连接USB。`r`n接好索尼A7M4的USB线、相机开机并选USB串流/网络摄像机模式，再点「重新检测」。"
      return
    }
    $script:camStatus.Text = "检测到 $($cams.Count) 台相机/采集设备，点下面的相机连接："
    foreach ($cam in $cams) {
      $b = New-Object System.Windows.Forms.Button
      $b.Text = "相机：$($cam.FriendlyName)`r`n点这里连接"
      $b.Size = New-Object System.Drawing.Size(520,64)
      $b.BackColor = [System.Drawing.Color]::FromArgb(38,48,82)
      $b.ForeColor = [System.Drawing.Color]::White
      $b.FlatStyle = 'Flat'
      $b.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 13, [System.Drawing.FontStyle]::Bold)
      $b.Tag = $cam.FriendlyName
      $b.Add_Click({
        param($sender,$e)
        $camName = $sender.Tag
        try {
          Start-Process 'microsoft.windows.camera:'
          $stepLabel.Text = "已连接相机：$camName`r`n相机画面在 Windows「相机」应用里看。"
        } catch {
          [System.Windows.Forms.MessageBox]::Show("连接 $camName 失败，请在开始菜单打开「相机」。", '相机设置') | Out-Null
        }
        $script:camDlg.Close()
      })
      $script:camPanel.Controls.Add($b)
    }
  }

  $script:camDlg.Add_Shown({ & $script:camRefresh })
  [void]$script:camDlg.ShowDialog($form)
}
Add-ActionButton '相机设置' 198 0 160 { Show-CameraDialog } "功能：检测USB相机`r`n显示检测到的相机型号，点相机条目连接看画面；没检测到提示请连接USB。`r`n`r`n点「打开」开始检测，双击按钮也可以直接检测。" | Out-Null

function Install-CameraControl {
  # 已装索尼 Imaging Edge Desktop / Remote 就直接打开
  $installed = $null
  $lnkRoots = @(
    [Environment]::GetFolderPath('Desktop'),
    'C:\Users\Public\Desktop',
    (Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs'),
    'C:\ProgramData\Microsoft\Windows\Start Menu\Programs'
  )
  foreach ($root in $lnkRoots) {
    if (-not $root -or -not (Test-Path $root)) { continue }
    foreach ($pat in @('Imaging Edge Desktop.lnk','Remote.lnk')) {
      $hit = Get-ChildItem $root -Filter $pat -Recurse -Depth 3 -File -ErrorAction SilentlyContinue | Select-Object -First 1
      if ($hit) { $installed = $hit.FullName; break }
    }
    if ($installed) { break }
  }
  if (-not $installed) {
    foreach ($root in @('C:\Program Files\Sony','C:\Program Files (x86)\Sony')) {
      if (-not (Test-Path $root)) { continue }
      $hit = Get-ChildItem $root -Recurse -Depth 4 -File -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -in @('Remote.exe','ImagingEdgeDesktop.exe','Imaging Edge Desktop.exe') } |
        Select-Object -First 1
      if ($hit) { $installed = $hit.FullName; break }
    }
  }
  if ($installed) {
    try {
      Start-Process $installed
      $stepLabel.Text = "已打开相机控制软件：Imaging Edge Desktop / Remote"
      return
    } catch {}
  }
  # 没装：直接下载到本地并打开安装，不弹选项、不跳登录页；没有D盘存工作台同目录
  if (Test-Path 'D:\') { $saveDir = 'D:\电脑控制相机' } else { $saveDir = Join-Path $scriptDir '电脑控制相机' }
  try { New-Item -ItemType Directory -Path $saveDir -Force | Out-Null } catch {
    [System.Windows.Forms.MessageBox]::Show("新建文件夹失败：$saveDir", '安装相机控制软件', 'OK', 'Error') | Out-Null
    return
  }
  $stepLabel.Text = "正在从索尼官网下载相机控制软件…`r`n保存到本地，下完自动打开安装。"
  $form.Refresh()
  $tmpFile = Join-Path $saveDir 'ied_download.tmp'
  try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $resp = Invoke-WebRequest -Uri 'https://support.d-imaging.sony.co.jp/disoft_DL/desktop_DL/win?fm=cn' -UseBasicParsing -OutFile $tmpFile -PassThru -TimeoutSec 300
  } catch {
    try { Start-Process 'https://creatorscloud.sony.net/catalog/zh-hans-cn/ie-desktop/index.html' } catch {}
    [System.Windows.Forms.MessageBox]::Show("从索尼官网下载失败，请检查网络。`r`n已打开索尼官方下载页，在页面点 Windows 按钮手动下载保存到本地。", '安装相机控制软件', 'OK', 'Error') | Out-Null
    return
  }
  $fileName = 'ied_installer.exe'
  try {
    $cd = $resp.Headers['Content-Disposition']
    if ($cd -and $cd -match 'filename="?([^";]+)"?') { $fileName = [IO.Path]::GetFileName($Matches[1]) }
  } catch {}
  if ($fileName -notmatch '\.exe$') { $fileName = 'ied_installer.exe' }
  $dest = Join-Path $saveDir $fileName
  $ok = $false
  try {
    $fs = [IO.File]::OpenRead($tmpFile)
    $buf = New-Object byte[] 2
    [void]$fs.Read($buf,0,2)
    $fs.Close()
    if ($buf[0] -eq 0x4D -and $buf[1] -eq 0x5A -and (Get-Item $tmpFile).Length -gt 1MB) { $ok = $true }
  } catch {}
  if (-not $ok) {
    try { Start-Process 'https://creatorscloud.sony.net/catalog/zh-hans-cn/ie-desktop/index.html' } catch {}
    [System.Windows.Forms.MessageBox]::Show("官网返回的不是安装包，没敢运行。`r`n已打开索尼官方下载页，在页面点 Windows 按钮手动下载保存到本地后双击安装。", '安装相机控制软件', 'OK', 'Error') | Out-Null
    return
  }
  Move-Item $tmpFile $dest -Force
  $stepLabel.Text = "下载完成：$dest`r`n正在打开安装向导…"
  try {
    Start-Process $dest
    [System.Windows.Forms.MessageBox]::Show("安装包已保存到 $dest，安装向导已打开。`r`n按向导装完后，打开 Imaging Edge Desktop，点主画面橙色「下载」按钮，再装 Remote（电脑控制相机）。", '安装相机控制软件') | Out-Null
  } catch {
    [System.Windows.Forms.MessageBox]::Show("安装包已保存到 $dest，但没能自动打开。`r`n请到 D:\电脑控制相机 双击它安装。", '安装相机控制软件', 'OK', 'Error') | Out-Null
  }
}
Add-ActionButton '安装相机控制软件' 606 0 220 { Install-CameraControl } "功能：索尼相机控制软件`r`n已装 Imaging Edge Desktop / Remote 直接打开；没装直接下载到本地安装（有D盘存 D:\电脑控制相机，没有存工作台同目录）。`r`n官网网址：https://creatorscloud.sony.net/catalog/zh-hans-cn/ie-desktop/index.html`r`n`r`n点「打开」执行，双击按钮也可以直接执行。" | Out-Null
Add-ActionButton '一键清临时缓存' 372 0 220 {
  $temp = $env:TEMP
  $files = Get-ChildItem $temp -Recurse -File -Force -ErrorAction SilentlyContinue
  $total = ($files | Measure-Object Length -Sum).Sum
  if ($null -eq $total) { $total = 0 }
  $mb = [math]::Round($total/1MB,1)
  $count = @($files).Count
  $ans = [System.Windows.Forms.MessageBox]::Show("临时文件夹共 $count 个文件，约 $mb MB。`n只删能删掉的，正在用的会自动跳过，不碰直播伴侣和你的文件。`n确定清理？", '清临时缓存', 'YesNo')
  if ($ans -ne 'Yes') { return }
  $freed = 0; $deleted = 0
  foreach ($f in $files) {
    try { $len=$f.Length; Remove-Item $f.FullName -Force -ErrorAction Stop; $freed+=$len; $deleted++ } catch {}
  }
  Get-ChildItem $temp -Recurse -Directory -Force -ErrorAction SilentlyContinue |
    Sort-Object FullName -Descending | ForEach-Object {
      try { Remove-Item $_.FullName -Force -ErrorAction Stop } catch {}
    }
  $freedMb = [math]::Round($freed/1MB,1)
  [System.Windows.Forms.MessageBox]::Show("清理完成：删了 $deleted 个文件，释放约 $freedMb MB。", '清临时缓存') | Out-Null
} "功能：一键清临时缓存`r`n只清临时文件夹里能删的文件，正在用的自动跳过，不碰直播伴侣和你的文件。清理前会弹窗确认。`r`n`r`n点「打开」开始清理，双击按钮也可以直接清理。" | Out-Null


function Show-HardwareInfo {
  $dlg = New-Object System.Windows.Forms.Form
  $dlg.Text = '硬件信息'
  $dlg.Size = New-Object System.Drawing.Size(980, 780)
  $dlg.StartPosition = 'CenterScreen'
  $dlg.BackColor = [System.Drawing.Color]::FromArgb(18,22,38)
  $dlg.ForeColor = [System.Drawing.Color]::White
  $dlg.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 12)
  $dlg.TopMost = $true
  try { $ico = Join-Path $scriptDir '蛋抱直播工作台.ico'; if (Test-Path $ico) { $dlg.Icon = New-Object System.Drawing.Icon($ico) } } catch {}
  $loading = New-Object System.Windows.Forms.Label
  $loading.Text = '正在读取这台电脑的硬件…'
  $loading.Location = New-Object System.Drawing.Point(30,30)
  $loading.AutoSize = $true
  $loading.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 16, [System.Drawing.FontStyle]::Bold)
  $dlg.Controls.Add($loading)
  $dlg.Add_Shown({
    # ===== 实时读取这台电脑（换电脑就显示那台的）=====
    $os = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
    $cs = Get-CimInstance Win32_ComputerSystem -ErrorAction SilentlyContinue
    $board = Get-CimInstance Win32_BaseBoard -ErrorAction SilentlyContinue | Select-Object -First 1
    $cpu = Get-CimInstance Win32_Processor -ErrorAction SilentlyContinue | Select-Object -First 1
    $mem = @(Get-CimInstance Win32_PhysicalMemory -ErrorAction SilentlyContinue)
    $gpu = @(Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue | Sort-Object AdapterRAM -Descending)
    $disks = @(Get-CimInstance Win32_DiskDrive -ErrorAction SilentlyContinue)
    $logical = @(Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' -ErrorAction SilentlyContinue | Sort-Object DeviceID)
    $sound = @(Get-CimInstance Win32_SoundDevice -ErrorAction SilentlyContinue)
    $net = @(Get-CimInstance Win32_NetworkAdapter -ErrorAction SilentlyContinue | Where-Object { $_.PhysicalAdapter })
    $mons = @()
    try {
      foreach ($m in (Get-CimInstance -Namespace root\wmi -ClassName WmiMonitorID -ErrorAction Stop)) {
        $name = -join ($m.UserFriendlyName | Where-Object { $_ -ne 0 } | ForEach-Object { [char]$_ })
        if ($name) { $mons += $name }
      }
    } catch {}
    if ($mons.Count -eq 0) { $mons = @(Get-CimInstance Win32_DesktopMonitor -ErrorAction SilentlyContinue | ForEach-Object { $_.Name }) }
    $screens = @([System.Windows.Forms.Screen]::AllScreens)

    # ===== 英文名翻成看得懂的说法 =====
    function Clean-Name($s) {
      if (-not $s) { return '' }
      $t = "$s"
      $t = $t -replace '\(R\)','' -replace '\(TM\)','' -replace '\s+CPU\s*@.*$','' -replace '_',' '
      $t = $t -replace 'NVIDIA GeForce','英伟达' -replace 'NVIDIA','英伟达'
      $t = $t -replace 'AMD Radeon','AMD' -replace 'Intel\(R\)','英特尔' -replace '\bIntel\b','英特尔'
      $t = $t -replace 'Colorful','七彩虹' -replace 'ASUSTeK COMPUTER INC\.?','华硕' -replace 'ASUSTeK','华硕'
      $t = $t -replace 'Gigabyte Technology Co\., Ltd\.?','技嘉' -replace 'GIGABYTE','技嘉'
      $t = $t -replace 'Micro-Star International Co\., Ltd\.?','微星' -replace 'ASRock','华擎'
      $t = $t -replace 'Lenovo','联想' -replace 'Dell Inc\.?','戴尔' -replace 'Hewlett-Packard','惠普' -replace '\bHP\b','惠普'
      $t = $t -replace 'To Be Filled By O\.E\.M\.','组装机' -replace 'System Product Name','组装机'
      $t = $t -replace 'Microsoft ','' -replace '\bCore\b','酷睿' -replace '\bRyzen\b','锐龙'
      return ($t -replace '\s+',' ').Trim()
    }
    function Fmt-Gb($bytes) {
      if (-not $bytes -or $bytes -le 0) { return '未知' }
      $gb = $bytes / 1GB
      if ($gb -ge 100) { return "$([math]::Round($gb))GB" }
      return "$([math]::Round($gb,1))GB"
    }

    $boardName = '未知主板'
    if ($board) { $boardName = Clean-Name "$($board.Manufacturer) $($board.Product)" }
    $pcName = '这台电脑'
    if ($cs) {
      $pcName = Clean-Name "$($cs.Manufacturer) $($cs.Model)"
      if (-not $pcName -or $pcName -match '组装机') { $pcName = '组装电脑' }
    }
    $sysName = '未知系统'
    if ($os) {
      $cap = "$($os.Caption)"
      $cap = $cap -replace 'Microsoft ',''
      $cap = $cap -replace 'Pro for Workstations','专业工作站版' -replace '\bPro\b','专业版'
      $cap = $cap -replace '\bHome\b','家庭版' -replace '\bEnterprise\b','企业版' -replace '\bEducation\b','教育版'
      $arch = "$($os.OSArchitecture)" -replace '-bit','位'
      $sysName = "$cap（$arch）"
    }
    $upText = '未知'
    if ($os -and $os.LastBootUpTime) {
      $up = (Get-Date) - $os.LastBootUpTime
      $parts = @()
      if ($up.Days -gt 0) { $parts += "$($up.Days)天" }
      if ($up.Hours -gt 0) { $parts += "$($up.Hours)小时" }
      $parts += "$($up.Minutes)分钟"
      $upText = $parts -join ''
    }

    # 内存：总共 / 已用 / 还剩
    $memTotal = 0; foreach ($s in $mem) { $memTotal += [int64]$s.Capacity }
    $memGb = [math]::Round($memTotal/1GB)
    $memUsedGb = $null; $memFreeGb = $null; $memPct = 0
    if ($os -and $os.TotalVisibleMemorySize -gt 0) {
      $memFreeGb = [math]::Round($os.FreePhysicalMemory/1MB,1)
      $memUsedGb = [math]::Round(($os.TotalVisibleMemorySize - $os.FreePhysicalMemory)/1MB,1)
      $memPct = [int][math]::Round(100 * ($os.TotalVisibleMemorySize - $os.FreePhysicalMemory) / $os.TotalVisibleMemorySize)
    }
    $memEach = ($mem | ForEach-Object { "$([math]::Round($_.Capacity/1GB))GB" }) -join ' + '
    $memSpeed = ''; if ($mem.Count -gt 0 -and $mem[0].Speed) { $memSpeed = "，频率 $($mem[0].Speed)MHz" }
    $memJudge = '偏少，直播加剪辑容易卡'
    if ($memGb -ge 32) { $memJudge = '很充足，直播、剪辑、开一堆软件同时跑也稳' }
    elseif ($memGb -ge 16) { $memJudge = '够用，直播和剪辑没问题' }
    elseif ($memGb -ge 8) { $memJudge = '勉强够用，同时开的软件别太多' }

    # 显卡：显存优先读注册表真值（系统读数有 4GB 上限）
    $vramMap = @{}
    try {
      $classKey = 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}'
      foreach ($k in (Get-ChildItem $classKey -ErrorAction SilentlyContinue)) {
        $p = Get-ItemProperty $k.PSPath -ErrorAction SilentlyContinue
        if ($p.DriverDesc -and $p.'HardwareInformation.qwMemorySize') {
          $vramMap["$($p.DriverDesc)"] = [int64]$p.'HardwareInformation.qwMemorySize'
        }
      }
    } catch {}
    $gpuLines = @(); $mainGpuName = ''; $mainVramGb = 0
    foreach ($g in $gpu) {
      $vramBytes = 0
      if ($vramMap.ContainsKey("$($g.Name)")) { $vramBytes = $vramMap["$($g.Name)"] }
      elseif ($g.AdapterRAM -and $g.AdapterRAM -gt 0) { $vramBytes = [int64]$g.AdapterRAM }
      $vramText = ''
      if ($vramBytes -gt 0) { $vramText = "，显存 $(Fmt-Gb $vramBytes)" }
      $gpuLines += "$(Clean-Name $g.Name)$vramText"
      if (-not $mainGpuName) {
        $mainGpuName = "$($g.Name)"
        if ($vramBytes -gt 0) { $mainVramGb = [math]::Round($vramBytes/1GB) }
      }
    }
    if ($gpuLines.Count -eq 0) { $gpuLines = @('没读到显卡信息') }
    $gpuLevel = 0
    if ($mainGpuName -match 'RTX\s?(40|50)\d\d|RTX\s?30[7-9]\d|RX\s?7\d\d\d') { $gpuLevel = 2 }
    elseif ($mainGpuName -match 'RTX|GTX\s?16|RX\s?[56]') { $gpuLevel = 1 }
    $gpuJudge = '偏弱，直播推流和剪辑都会吃力'
    if ($gpuLevel -eq 2) { $gpuJudge = '很强，直播推流、剪辑都轻松；本地 AI 生图可以，AI 视频显存吃力' }
    elseif ($gpuLevel -eq 1) { $gpuJudge = '够用，直播和剪辑没问题；本地 AI 生图勉强，AI 视频吃力' }

    # 处理器
    $cpuName = '未知处理器'; $cpuSpec = ''; $cpuJudge = ''
    if ($cpu) {
      $cpuName = Clean-Name $cpu.Name
      $cpuSpec = "$($cpu.NumberOfCores) 核 / $($cpu.NumberOfLogicalProcessors) 线程"
      if ($cpu.MaxClockSpeed) { $cpuSpec += "，最高约 $([math]::Round($cpu.MaxClockSpeed/1000,1)) GHz" }
      if ($cpu.NumberOfCores -ge 10) { $cpuJudge = '很强劲，多开软件、剪辑导出都快' }
      elseif ($cpu.NumberOfCores -ge 6) { $cpuJudge = '够用，直播和剪辑没问题' }
      elseif ($cpu.NumberOfCores -ge 4) { $cpuJudge = '日常够用，重剪辑会慢一点' }
      else { $cpuJudge = '偏弱，直播和剪辑容易卡' }
    }

    # 顶部一句话总结（按真实硬件判断，不写死）
    if ($gpuLevel -eq 2 -and $memGb -ge 32) { $summary = '直播够用 · 剪辑够用 · AI 生图可以，AI 视频吃力' }
    elseif ($gpuLevel -eq 2) { $summary = '直播够用 · 剪辑够用 · AI 生图可以' }
    elseif ($gpuLevel -eq 1 -and $memGb -ge 16) { $summary = '直播够用 · 剪辑能剪 · AI 生图勉强、视频吃力' }
    elseif ($gpuLevel -eq 1) { $summary = '直播够用 · 剪辑能剪 · 内存偏紧' }
    elseif ($memGb -ge 16) { $summary = '日常和直播勉强 · 剪辑慢 · AI 不建议在这台跑' }
    else { $summary = '日常够用 · 直播和剪辑都吃力' }

    # 硬盘：每个盘总共 / 还剩 + 进度条
    $diskBars = @(); $diskNotes = @()
    foreach ($d in $logical) {
      if (-not $d.Size -or $d.Size -le 0) { continue }
      $usedPct = [int][math]::Round(100 * ($d.Size - $d.FreeSpace) / $d.Size)
      $label = "$($d.DeviceID) 盘"
      if ($d.VolumeName) { $label += "（$($d.VolumeName)）" }
      $diskBars += @{ label=$label; pct=$usedPct; text="总共 $(Fmt-Gb $d.Size)，还剩 $(Fmt-Gb $d.FreeSpace)，已用 $usedPct%" }
      if ($d.FreeSpace -lt 20GB) { $diskNotes += "$($d.DeviceID) 盘快满了，录屏和素材建议挪走或清一清。" }
    }
    $diskModelLines = @($disks | ForEach-Object {
      $sz = ''; if ($_.Size) { $sz = "，$(Fmt-Gb $_.Size)" }
      "硬盘：$(Clean-Name $_.Model)$sz"
    })

    # 显示器
    $monLines = @()
    for ($i=0; $i -lt $mons.Count; $i++) {
      $res = ''
      if ($i -lt $screens.Count) { $res = "，分辨率 $($screens[$i].Bounds.Width)×$($screens[$i].Bounds.Height)" }
      $monLines += "第 $($i+1) 台：$(Clean-Name $mons[$i])$res"
    }
    if ($monLines.Count -eq 0) { $monLines = @("共 $($screens.Count) 台显示器") }
    $monJudge = "共 $($screens.Count) 台"
    if ($screens.Count -ge 2) { $monJudge += '，一块看直播画面、一块操作，正好' }

    $memBarText = "总共 ${memGb}GB"
    if ($null -ne $memUsedGb) { $memBarText = "总共 ${memGb}GB，现在已用 ${memUsedGb}GB，还剩 ${memFreeGb}GB" }

    $cards = @(
      @{ t='电脑概况'; lines=@("$pcName", "主板：$boardName", "这次已开机：$upText"); bars=@() },
      @{ t='处理器（电脑的大脑）'; lines=@($cpuName, $cpuSpec, $cpuJudge); bars=@() },
      @{ t='显卡（管画面和推流）'; lines=@($gpuLines + @($gpuJudge)); bars=@() },
      @{ t='内存（同时开多少软件）'; lines=@("${memGb}GB（$($mem.Count) 条：$memEach$memSpeed）", $memJudge);
         bars=@(@{ label='内存占用'; pct=$memPct; text=$memBarText }) },
      @{ t='硬盘（存素材和录屏）'; lines=@($diskModelLines + $diskNotes); bars=$diskBars },
      @{ t='显示器'; lines=@($monLines + @($monJudge)); bars=@() },
      @{ t='系统'; lines=@($sysName, "电脑名字：$($env:COMPUTERNAME)"); bars=@() }
    )

    # ===== 画界面：深色底 + 卡片 =====
    $dlg.Controls.Remove($loading)
    $title = New-Object System.Windows.Forms.Label
    $title.Text = '这台电脑怎么样'
    $title.Location = New-Object System.Drawing.Point(28,18)
    $title.AutoSize = $true
    $title.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 20, [System.Drawing.FontStyle]::Bold)
    $dlg.Controls.Add($title)
    $sum = New-Object System.Windows.Forms.Label
    $sum.Text = $summary
    $sum.Location = New-Object System.Drawing.Point(28,58)
    $sum.Size = New-Object System.Drawing.Size(900,34)
    $sum.ForeColor = [System.Drawing.Color]::FromArgb(80,230,140)
    $sum.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 15, [System.Drawing.FontStyle]::Bold)
    $dlg.Controls.Add($sum)

    $scroll = New-Object System.Windows.Forms.Panel
    $scroll.Location = New-Object System.Drawing.Point(16,100)
    $scroll.Size = New-Object System.Drawing.Size(932,596)
    $scroll.AutoScroll = $true
    $dlg.Controls.Add($scroll)

    $y = 4
    foreach ($c in $cards) {
      $lineCount = @($c.lines | Where-Object { $_ }).Count
      $barCount = @($c.bars).Count
      $cardH = 52 + $lineCount*30 + $barCount*56 + 12
      $card = New-Object System.Windows.Forms.Panel
      $card.Location = New-Object System.Drawing.Point(8,$y)
      $card.Size = New-Object System.Drawing.Size(892,$cardH)
      $card.BackColor = [System.Drawing.Color]::FromArgb(38,48,82)
      $ct = New-Object System.Windows.Forms.Label
      $ct.Text = $c.t
      $ct.Location = New-Object System.Drawing.Point(18,12)
      $ct.AutoSize = $true
      $ct.ForeColor = [System.Drawing.Color]::FromArgb(140,190,255)
      $ct.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 15, [System.Drawing.FontStyle]::Bold)
      $card.Controls.Add($ct)
      $ly = 48
      foreach ($ln in @($c.lines | Where-Object { $_ })) {
        $lb = New-Object System.Windows.Forms.Label
        $lb.Text = $ln
        $lb.Location = New-Object System.Drawing.Point(18,$ly)
        $lb.Size = New-Object System.Drawing.Size(856,28)
        $lb.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 13)
        $card.Controls.Add($lb)
        $ly += 30
      }
      foreach ($b in @($c.bars)) {
        $bl = New-Object System.Windows.Forms.Label
        $bl.Text = "$($b.label)：$($b.text)"
        $bl.Location = New-Object System.Drawing.Point(18,$ly)
        $bl.Size = New-Object System.Drawing.Size(856,26)
        $bl.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 12)
        $card.Controls.Add($bl)
        $track = New-Object System.Windows.Forms.Panel
        $track.Location = New-Object System.Drawing.Point(18,($ly+28))
        $track.Size = New-Object System.Drawing.Size(856,14)
        $track.BackColor = [System.Drawing.Color]::FromArgb(24,30,52)
        $fillW = [int][math]::Max(4, 856 * [math]::Min(100,[math]::Max(0,$b.pct)) / 100)
        $fill = New-Object System.Windows.Forms.Panel
        $fill.Location = New-Object System.Drawing.Point(0,0)
        $fill.Size = New-Object System.Drawing.Size($fillW,14)
        if ($b.pct -ge 90) { $fill.BackColor = [System.Drawing.Color]::FromArgb(230,80,80) }
        elseif ($b.pct -ge 75) { $fill.BackColor = [System.Drawing.Color]::FromArgb(240,190,70) }
        else { $fill.BackColor = [System.Drawing.Color]::FromArgb(80,230,140) }
        $track.Controls.Add($fill)
        $card.Controls.Add($track)
        $ly += 56
      }
      $scroll.Controls.Add($card)
      $y += $cardH + 14
    }

    # 底部折叠：声卡 / 网卡等小字详情，默认收起
    $detailLines = @()
    foreach ($s in $sound) { $detailLines += "声卡：$(Clean-Name $s.Name)" }
    foreach ($n in $net) { $detailLines += "网卡：$(Clean-Name $n.Name)" }
    if ($detailLines.Count -eq 0) { $detailLines = @('没有更多详情') }
    $detailBtn = New-Object System.Windows.Forms.Button
    $detailBtn.Text = '看更多详情（声卡、网卡）'
    $detailBtn.Location = New-Object System.Drawing.Point(8,$y)
    $detailBtn.Size = New-Object System.Drawing.Size(300,40)
    $detailBtn.FlatStyle = 'Flat'
    $detailBtn.BackColor = [System.Drawing.Color]::FromArgb(58,70,120)
    $detailBtn.ForeColor = [System.Drawing.Color]::White
    $detailBtn.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 12)
    $scroll.Controls.Add($detailBtn)
    $detail = New-Object System.Windows.Forms.Label
    $detail.Text = ($detailLines -join "`r`n")
    $detail.Location = New-Object System.Drawing.Point(18,($y+50))
    $detail.Size = New-Object System.Drawing.Size(856,($detailLines.Count*26+10))
    $detail.ForeColor = [System.Drawing.Color]::FromArgb(170,180,210)
    $detail.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 11)
    $detail.Visible = $false
    $scroll.Controls.Add($detail)
    $detailBtn.Add_Click({
      $detail.Visible = -not $detail.Visible
      if ($detail.Visible) { $detailBtn.Text = '收起详情' } else { $detailBtn.Text = '看更多详情（声卡、网卡）' }
    }.GetNewClosure())

    $closeBtn = New-Object System.Windows.Forms.Button
    $closeBtn.Text = '关闭'
    $closeBtn.Location = New-Object System.Drawing.Point(828,708)
    $closeBtn.Size = New-Object System.Drawing.Size(120,40)
    $closeBtn.FlatStyle = 'Flat'
    $closeBtn.BackColor = [System.Drawing.Color]::FromArgb(58,70,120)
    $closeBtn.ForeColor = [System.Drawing.Color]::White
    $closeBtn.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 13)
    $closeBtn.Add_Click({ $dlg.Close() })
    $dlg.Controls.Add($closeBtn)
  })
  [void]$dlg.ShowDialog($form)
}
Add-ActionButton '硬件信息' 24 0 160 { Show-HardwareInfo } "功能：硬件信息`r`n一句话总结这台电脑直播、剪辑、AI够不够用，再分卡片看处理器、显卡、内存、硬盘、显示器、系统，全中文。`r`n`r`n点「打开」查看，双击按钮也可以直接查看。" | Out-Null

# ===== 主端管理：每30秒自动报到；暂停30秒内生效 =====
# Supabase 地址和公开钥匙（anon key）填好后才启用；管理钥匙（service_role）绝不写进代码
$script:SupabaseUrl = 'https://ulyzjmdqumptrfgqckng.supabase.co'
$script:SupabaseAnonKey = 'sb_publishable_v0KvKGilT--abrFnX3uczQ_8HxOQljL'
function Invoke-SupabaseRpc($fn, $body) {
  if (-not $script:SupabaseUrl -or -not $script:SupabaseAnonKey) { return $null }
  try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $headers = @{ apikey = $script:SupabaseAnonKey; Authorization = "Bearer $script:SupabaseAnonKey" }
    $json = $body | ConvertTo-Json -Depth 5
    $result = Invoke-RestMethod -Uri "$script:SupabaseUrl/rest/v1/rpc/$fn" -Method Post -Headers $headers -ContentType 'application/json' -Body $json -TimeoutSec 8
    return ,$result
  } catch { return $null }
}
function Get-DeviceId {
  if ($config.PSObject.Properties['deviceId'] -and $config.deviceId) { return [string]$config.deviceId }
  $id = [guid]::NewGuid().ToString()
  if ($config.PSObject.Properties['deviceId']) { $config.deviceId = $id } else { $config | Add-Member -NotePropertyName deviceId -NotePropertyValue $id }
  try { Save-Config $config } catch {}
  return $id
}
function Show-CheckinSetup {
  $dlg=New-Object System.Windows.Forms.Form
  $dlg.Text='蛋抱工作台登录'; $dlg.Size=New-Object System.Drawing.Size(780,540); $dlg.StartPosition='CenterScreen'; $dlg.TopMost=$true; $dlg.WindowState='Normal'; $dlg.ShowInTaskbar=$true; $dlg.Add_Shown({ $dlg.WindowState='Normal'; $dlg.Activate(); $dlg.BringToFront() }); $dlg.MinimizeBox=$false; $dlg.MaximizeBox=$false
  $dlg.BackColor=[System.Drawing.Color]::FromArgb(24,30,52); $dlg.ForeColor=[System.Drawing.Color]::White
  $dlg.Font=New-Object System.Drawing.Font('Microsoft YaHei UI',12)
  function Mk($type,$txt,$x,$y,$w,$h,$parent){
    $c=New-Object System.Windows.Forms.$type; $c.Text=$txt
    $c.Location=New-Object System.Drawing.Point($x,$y); $c.Size=New-Object System.Drawing.Size($w,$h)
    if($type -eq 'Button'){$c.FlatStyle='Flat'}
    try { $c.AutoSize=$false } catch {}
    $parent.Controls.Add($c); return $c
  }
  $verTip = "当前版本 v$script:WorkbenchVersion，已是新版本。鼠标放上去看。"
  if ($script:UpdatePending -and $script:RemoteVersion) { $verTip = "当前版本 v$script:WorkbenchVersion，有新版本 v$script:RemoteVersion，正在自动更新，不用点。" }
  $tip=Mk Label $verTip 24 14 720 26 $dlg; $tip.TextAlign='MiddleCenter'
  if ($script:UpdatePending) {
    $dlg.Add_Shown({
      if ($script:updateTimer) { try { $script:updateTimer.Stop(); $script:updateTimer.Dispose() } catch {} }
      $script:updateTimer = New-Object System.Windows.Forms.Timer; $script:updateTimer.Interval = 900
      $script:updateTimer.Add_Tick({
        try { if ($script:updateTimer) { $script:updateTimer.Stop(); $script:updateTimer.Dispose(); $script:updateTimer = $null } } catch {}
        $script:ApplyUpdateNow = $true; Test-WorkbenchUpdate
      })
      $script:updateTimer.Start()
    })
  }
  $masterHead=Mk Button '主端' 24 48 352 52 $dlg
  $clientHead=Mk Button '客端' 388 48 352 52 $dlg
  foreach($hd in @($masterHead,$clientHead)){$hd.Font=New-Object System.Drawing.Font('Microsoft YaHei UI',16,[System.Drawing.FontStyle]::Bold)}
  $masterPanel=Mk Panel '' 24 112 352 380 $dlg; $masterPanel.BackColor=[System.Drawing.Color]::FromArgb(32,44,78)
  $clientPanel=Mk Panel '' 388 112 352 380 $dlg; $clientPanel.BackColor=[System.Drawing.Color]::FromArgb(32,44,78)
  $blue=[System.Drawing.Color]::FromArgb(37,99,235); $grey=[System.Drawing.Color]::FromArgb(51,65,85)
  $script:loginSide='master'
  $showMaster={ $script:loginSide='master'; $masterPanel.Visible=$true; $clientPanel.Visible=$true; $masterHead.BackColor=$blue; $clientHead.BackColor=$grey; foreach($c in $masterPanel.Controls){$c.Enabled=$true}; foreach($c in $clientPanel.Controls){$c.Enabled=$false} }.GetNewClosure()
  $showClient={ $script:loginSide='client'; $masterPanel.Visible=$true; $clientPanel.Visible=$true; $clientHead.BackColor=$blue; $masterHead.BackColor=$grey; foreach($c in $clientPanel.Controls){$c.Enabled=$true}; foreach($c in $masterPanel.Controls){$c.Enabled=$false} }.GetNewClosure()
  $masterHead.Add_MouseEnter($showMaster); $masterHead.Add_Click($showMaster); $masterPanel.Add_MouseEnter($showMaster)
  $clientHead.Add_MouseEnter($showClient); $clientHead.Add_Click($showClient); $clientPanel.Add_MouseEnter($showClient)
  [void](Mk Label "主端不用填邀请码。`r`n只生成邀请码。" 20 16 312 52 $masterPanel)
  [void](Mk Label '填邮箱' 20 78 312 26 $masterPanel)
  $emBox=Mk TextBox '' 20 106 312 34 $masterPanel; if($config.PSObject.Properties['masterEmail']){$emBox.Text=[string]$config.masterEmail}
  [void](Mk Label '填密码' 20 152 312 26 $masterPanel)
  $pwBox=Mk TextBox '' 20 180 252 34 $masterPanel; $pwBox.UseSystemPasswordChar=$true
  $pwEye=Mk Button '显示' 280 180 52 34 $masterPanel
  $pwEye.Add_Click({ if($pwBox.UseSystemPasswordChar){$pwBox.UseSystemPasswordChar=$false;$pwEye.Text='隐藏'}else{$pwBox.UseSystemPasswordChar=$true;$pwEye.Text='显示'} })
  $skip=Mk Button '我是主端' 20 236 312 48 $masterPanel; $skip.BackColor=$blue; $skip.ForeColor=[System.Drawing.Color]::White
  $skip.Add_Click({
    $rows=Invoke-SupabaseRpc 'master_list' @{p_email=$emBox.Text.Trim();p_password=$pwBox.Text}
    if($null -eq $rows){[void][System.Windows.Forms.MessageBox]::Show('主端邮箱或密码不对。','主端登录');return}
    foreach($pair in @(@('isMaster',$true),@('masterEmail',$emBox.Text.Trim()),@('checkinName','主端'))){
      if($config.PSObject.Properties[$pair[0]]){$config.($pair[0])=$pair[1]}else{$config|Add-Member -NotePropertyName $pair[0] -NotePropertyValue $pair[1]}
    }
    try{Save-Config $config}catch{}
    $script:loggedIn=$true; $dlg.Tag=@('主端','MASTER');$dlg.DialogResult='OK';$dlg.Close()
  })
  [void](Mk Label "必须填邀请码，不填用不了。`r`n没有邀请码联系QQ：1595379405`r`n只报到名字、电脑名、版本号。" 20 16 312 78 $clientPanel)
  [void](Mk Label '填名字' 20 78 312 26 $clientPanel)
  $nameBox=Mk TextBox '' 20 106 312 34 $clientPanel; if($config.PSObject.Properties['checkinName'] -and $config.checkinName -ne '主端'){$nameBox.Text=[string]$config.checkinName}
  [void](Mk Label '填邀请码' 20 152 312 26 $clientPanel)
  $codeBox=Mk TextBox '' 20 180 252 34 $clientPanel; $codeBox.UseSystemPasswordChar=$true
  $codeEye=Mk Button '显示' 280 180 52 34 $clientPanel
  $codeEye.Add_Click({ if($codeBox.UseSystemPasswordChar){$codeBox.UseSystemPasswordChar=$false;$codeEye.Text='隐藏'}else{$codeBox.UseSystemPasswordChar=$true;$codeEye.Text='显示'} })
  $ok=Mk Button '登录进入' 20 236 312 48 $clientPanel; $ok.BackColor=$blue; $ok.ForeColor=[System.Drawing.Color]::White
  $ok.Add_Click({
    $nm=$nameBox.Text.Trim(); $cd=$codeBox.Text.Trim()
    if(-not $nm -or -not $cd){[void][System.Windows.Forms.MessageBox]::Show('名字和邀请码都要填，不填用不了。没有邀请码联系QQ：1595379405','客端登录');return}
    $res=Invoke-SupabaseRpc 'checkin' @{p_device=(Get-DeviceId);p_name=$nm;p_computer=$env:COMPUTERNAME;p_version=$script:WorkbenchVersion;p_invite=$cd}
    if($null -eq $res){[void][System.Windows.Forms.MessageBox]::Show('邀请码不对，或连不上服务器。没有邀请码联系QQ：1595379405','客端登录');return}
    if([bool]$res){[void][System.Windows.Forms.MessageBox]::Show('已被主端暂停，请联系主端恢复。','客端登录');return}
    foreach($pair in @(@('isMaster',$false),@('checkinName',$nm),@('inviteCode',$cd))){
      if($config.PSObject.Properties[$pair[0]]){$config.($pair[0])=$pair[1]}else{$config|Add-Member -NotePropertyName $pair[0] -NotePropertyValue $pair[1]}
    }
    try{Save-Config $config}catch{}
    $script:loggedIn=$true; $dlg.Tag=@($nm,$cd);$dlg.DialogResult='OK';$dlg.Close()
  })
  # 左右输入框严格同高对齐：邮箱/名字一排，密码/邀请码一排
  foreach($pair in @(@($emBox,$nameBox,106),@($pwBox,$codeBox,180))){
    foreach($box in @($pair[0],$pair[1])){ $box.AutoSize=$false; $box.Location=New-Object System.Drawing.Point(20,$pair[2]); $box.Height=34 }
  }
  $emBox.Width=312; $nameBox.Width=312; $pwBox.Width=252; $codeBox.Width=252
  $pwEye.Location=New-Object System.Drawing.Point(280,180); $pwEye.Size=New-Object System.Drawing.Size(52,34)
  $codeEye.Location=New-Object System.Drawing.Point(280,180); $codeEye.Size=New-Object System.Drawing.Size(52,34)
  & $showMaster
  if($dlg.ShowDialog() -eq 'OK' -and $dlg.Tag -and $dlg.Tag[0] -and $dlg.Tag[1]){
    foreach($pair in @(@('checkinName',$dlg.Tag[0]),@('inviteCode',$dlg.Tag[1]))){
      if($config.PSObject.Properties[$pair[0]]){$config.($pair[0])=$pair[1]}else{$config|Add-Member -NotePropertyName $pair[0] -NotePropertyValue $pair[1]}
    }
    try{Save-Config $config}catch{}; return $true
  }
  return $false
}
function Set-PausedOverlay($paused) {
  if ($paused) {
    if (-not $script:pauseOverlay) {
      $script:pauseOverlay = New-Object System.Windows.Forms.Panel
      $script:pauseOverlay.BackColor = [System.Drawing.Color]::FromArgb(40,16,24)
      $script:pauseOverlay.Dock = 'Fill'
      $pl = New-Object System.Windows.Forms.Label
      $pl.Text = "已被主端暂停`r`n请联系主端恢复后，点下面按钮重新检查。"
      $pl.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 22, [System.Drawing.FontStyle]::Bold)
      $pl.ForeColor = [System.Drawing.Color]::White
      $pl.TextAlign = 'MiddleCenter'; $pl.Dock = 'Top'; $pl.Height = 220
      $script:pauseOverlay.Controls.Add($pl)
      $rb = New-Object System.Windows.Forms.Button
      $rb.Text = '重新检查'; $rb.Size = New-Object System.Drawing.Size(240,56)
      $rb.Location = New-Object System.Drawing.Point(420,260); $rb.FlatStyle = 'Flat'
      $rb.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 16, [System.Drawing.FontStyle]::Bold)
      $rb.Add_Click({ Invoke-Checkin $true })
      $script:pauseOverlay.Controls.Add($rb)
      $form.Controls.Add($script:pauseOverlay)
    }
    $script:pauseOverlay.Visible = $true
    $script:pauseOverlay.BringToFront()
  } elseif ($script:pauseOverlay) {
    $script:pauseOverlay.Visible = $false
  }
}
function Invoke-Checkin($force) {
  if (-not $script:SupabaseUrl -or -not $script:SupabaseAnonKey) { return }
  $name = $null; $code = $null
  if ($config.PSObject.Properties['checkinName']) { $name = [string]$config.checkinName }
  if ($config.PSObject.Properties['inviteCode']) { $code = [string]$config.inviteCode }
  if ($script:loggedIn -and $config.PSObject.Properties['isMaster'] -and $config.isMaster) { Set-PausedOverlay $false; return }
  if (-not $script:loggedIn -or -not $name -or -not $code) {
    Set-PausedOverlay $true
    if (-not (Show-CheckinSetup)) { return }
    if ($script:loggedIn -and $config.PSObject.Properties['isMaster'] -and $config.isMaster) { Set-PausedOverlay $false; return }
    $name = [string]$config.checkinName; $code = [string]$config.inviteCode
  }
  $res = Invoke-SupabaseRpc 'checkin' @{ p_device = (Get-DeviceId); p_name = $name; p_computer = $env:COMPUTERNAME; p_version = $script:WorkbenchVersion; p_invite = $code }
  if ($null -eq $res) { return }
  Set-PausedOverlay ([bool]$res)
}
function Start-Checkin {
  Invoke-Checkin $false
  if (-not $script:checkinTimer) {
    $script:checkinTimer = New-Object System.Windows.Forms.Timer
    $script:checkinTimer.Interval = 30000
    $script:checkinTimer.Add_Tick({ Invoke-Checkin $false })
    $script:checkinTimer.Start()
  }
}
function Show-MasterPanel {
  if (-not $script:SupabaseUrl -or -not $script:SupabaseAnonKey) {
    [void][System.Windows.Forms.MessageBox]::Show('主端还没配置服务器。配置好后这里能看谁在用、暂停和恢复。', '主端管理')
    return
  }
  $dlg = New-Object System.Windows.Forms.Form
  $dlg.Text = '主端管理'
  $dlg.Size = New-Object System.Drawing.Size(760,660)
  $dlg.StartPosition = 'CenterParent'
  $dlg.BackColor = [System.Drawing.Color]::FromArgb(24,30,52)
  $dlg.ForeColor = [System.Drawing.Color]::White
  $dlg.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 12)
  $pwLabel = New-Object System.Windows.Forms.Label
  $emLabel = New-Object System.Windows.Forms.Label
  $emLabel.Text = 'QQ邮箱'; $emLabel.Location = New-Object System.Drawing.Point(24,20); $emLabel.AutoSize = $true
  $dlg.Controls.Add($emLabel)
  $emBox = New-Object System.Windows.Forms.TextBox
  if ($config.PSObject.Properties['masterEmail']) { $emBox.Text = [string]$config.masterEmail }
  $emBox.Location = New-Object System.Drawing.Point(110,16); $emBox.Size = New-Object System.Drawing.Size(240,32)
  $dlg.Controls.Add($emBox)
  $pwLabel = New-Object System.Windows.Forms.Label
  $pwLabel.Text = '密码'; $pwLabel.Location = New-Object System.Drawing.Point(366,20); $pwLabel.AutoSize = $true
  $dlg.Controls.Add($pwLabel)
  $pwBox = New-Object System.Windows.Forms.TextBox
  $pwBox.UseSystemPasswordChar = $true
  $pwBox.Location = New-Object System.Drawing.Point(430,16); $pwBox.Size = New-Object System.Drawing.Size(220,32)
  $dlg.Controls.Add($pwBox)
  $countLabel = New-Object System.Windows.Forms.Label
  $countLabel.Text = '用QQ邮箱和密码登录。点刷新看在线，点生成邀请码一人一码。'
  $countLabel.Location = New-Object System.Drawing.Point(24,60); $countLabel.Size = New-Object System.Drawing.Size(700,30)
  $dlg.Controls.Add($countLabel)
  $list = New-Object System.Windows.Forms.ListBox
  $list.Location = New-Object System.Drawing.Point(24,96); $list.Size = New-Object System.Drawing.Size(700,380)
  $list.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 13)
  $dlg.Controls.Add($list)
  $script:masterRows = @()
  $refresh = New-Object System.Windows.Forms.Button
  $refresh.Text = '刷新列表'; $refresh.Location = New-Object System.Drawing.Point(24,496); $refresh.Size = New-Object System.Drawing.Size(180,48); $refresh.FlatStyle = 'Flat'
  $refresh.Add_Click({
    $rows = Invoke-SupabaseRpc 'master_list' @{ p_email = $emBox.Text.Trim(); p_password = $pwBox.Text }
    $list.Items.Clear(); $script:masterRows = @()
    if ($null -eq $rows) { $countLabel.Text = '邮箱或密码不对，或连不上服务器。'; return }
    if ($config.PSObject.Properties['masterEmail']) { $config.masterEmail = $emBox.Text.Trim() } else { $config | Add-Member -NotePropertyName masterEmail -NotePropertyValue $emBox.Text.Trim() }
    try { Save-Config $config } catch {}
    $script:masterRows = @($rows)
    $countLabel.Text = "共 $($script:masterRows.Count) 台电脑。"
    foreach ($r in $script:masterRows) {
      $state = if ($r.paused) { '已暂停' } else { '正常' }
      $online = '离线'
      try { if (((Get-Date) - [datetime]$r.last_seen).TotalSeconds -lt 90) { $online = '在线' } } catch {}
      [void]$list.Items.Add("$($r.name)｜$($r.computer)｜版本 $($r.version)｜$online｜最后报到 $($r.last_seen)｜$state")
    }
  })
  $dlg.Controls.Add($refresh)
  $pauseBtn = New-Object System.Windows.Forms.Button
  $pauseBtn.Text = '暂停选中'; $pauseBtn.Location = New-Object System.Drawing.Point(224,496); $pauseBtn.Size = New-Object System.Drawing.Size(180,48); $pauseBtn.FlatStyle = 'Flat'
  $pauseBtn.Add_Click({
    if ($list.SelectedIndex -lt 0) { return }
    $row = $script:masterRows[$list.SelectedIndex]
    [void](Invoke-SupabaseRpc 'master_set_paused' @{ p_email = $emBox.Text.Trim(); p_password = $pwBox.Text; p_device = [string]$row.device_id; p_paused = $true })
    $refresh.PerformClick()
  })
  $dlg.Controls.Add($pauseBtn)
  $resumeBtn = New-Object System.Windows.Forms.Button
  $resumeBtn.Text = '恢复选中'; $resumeBtn.Location = New-Object System.Drawing.Point(424,496); $resumeBtn.Size = New-Object System.Drawing.Size(180,48); $resumeBtn.FlatStyle = 'Flat'
  $resumeBtn.Add_Click({
    if ($list.SelectedIndex -lt 0) { return }
    $row = $script:masterRows[$list.SelectedIndex]
    [void](Invoke-SupabaseRpc 'master_set_paused' @{ p_email = $emBox.Text.Trim(); p_password = $pwBox.Text; p_device = [string]$row.device_id; p_paused = $false })
    $refresh.PerformClick()
  })
  $dlg.Controls.Add($resumeBtn)
  $inviteBtn = New-Object System.Windows.Forms.Button
  $inviteBtn.Text = '生成邀请码'; $inviteBtn.Location = New-Object System.Drawing.Point(24,552); $inviteBtn.Size = New-Object System.Drawing.Size(220,48); $inviteBtn.FlatStyle = 'Flat'
  $script:lastInviteCode = ''
  $inviteBox = New-Object System.Windows.Forms.TextBox
  $inviteBox.Location = New-Object System.Drawing.Point(264,552); $inviteBox.Size = New-Object System.Drawing.Size(220,48)
  $inviteBox.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 16, [System.Drawing.FontStyle]::Bold)
  $inviteBox.ReadOnly = $true; $inviteBox.Text = '邀请码在这里'
  $dlg.Controls.Add($inviteBox)
  $copyInviteBtn = New-Object System.Windows.Forms.Button
  $copyInviteBtn.Text = '复制邀请码'; $copyInviteBtn.Location = New-Object System.Drawing.Point(504,552); $copyInviteBtn.Size = New-Object System.Drawing.Size(220,48); $copyInviteBtn.FlatStyle = 'Flat'
  $copyInviteBtn.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 14, [System.Drawing.FontStyle]::Bold)
  $copyInviteBtn.Enabled = $false
  $copyInviteBtn.Add_Click({
    if ($script:lastInviteCode) {
      [System.Windows.Forms.Clipboard]::SetText([string]$script:lastInviteCode)
      $countLabel.Text = "邀请码已复制：$script:lastInviteCode，可以粘贴发给对方了。"
    }
  })
  $dlg.Controls.Add($copyInviteBtn)
  $inviteBtn.Add_Click({
    $code = Invoke-SupabaseRpc 'master_create_invite' @{ p_email = $emBox.Text.Trim(); p_password = $pwBox.Text }
    if ($code) {
      $script:lastInviteCode = [string]$code
      $inviteBox.Text = [string]$code
      $copyInviteBtn.Enabled = $true
      [System.Windows.Forms.Clipboard]::SetText([string]$code)
      $countLabel.Text = "邀请码：$code，已自动复制。一人一码，用过就绑那台电脑。也可以点「复制邀请码」再复制一次。"
    }
    else { $countLabel.Text = '生成失败：邮箱或密码不对，或连不上服务器。' }
  })
  $dlg.Controls.Add($inviteBtn)
  [void]$dlg.ShowDialog($form)
}
Add-ActionButton '主端管理' 24 0 160 { Show-MasterPanel } "功能：主端管理`r`n看有几台电脑报到过、具体是谁、最后报到时间；可以暂停和恢复对方。`r`n对方每30秒自动报到。`r`n`r`n点「打开」进入，双击按钮也可以直接进入。" | Out-Null


# ===== 分类横排（运行中+八类顶部横排，悬停切换；系统工具单独放最底下常显）=====
$groups = @(
  @{ title='运行中'; items=@(); icons=@() },
  @{ title='直播开播'; items=@('OBS','快手直播伴侣','直播伴侣','Studio声卡','小红花音效助手'); icons=@('OBS','快手直播伴侣') },
  @{ title='AI工具'; items=@('Muse','Claude','Gemini','豆包','即梦','ChatGPT','CC Switch','AIRumo','WorkBuddy','Codex汉化','Marvis'); icons=@('Muse','Claude') },
  @{ title='剪辑修图'; items=@('剪映专业版','Wink','美图秀秀','像素蛋糕','像素吐司'); icons=@('剪映专业版','Wink') },
  @{ title='音乐娱乐'; items=@('酷狗音乐','汽水音乐','哔哩哔哩','Steam','小红书','抖音','快手'); icons=@('酷狗音乐','哔哩哔哩') },
  @{ title='通讯'; items=@('微信','QQ'); icons=@('微信','QQ') },
  @{ title='办公文件'; items=@('WPS','百度网盘'); icons=@('WPS','百度网盘') },
  @{ title='远程驱动'; items=@('向日葵','ToDesk','驱动总裁','NVIDIA App'); icons=@('向日葵','ToDesk') },
  @{ title='VPN'; items=@('SakuraCat'); icons=@('SakuraCat') }
)
$systemGroup = @{ title='系统工具'; items=@('硬件信息','相机设置','声音设置','安装相机控制软件','打开D盘','打开E盘','打开U盘','刷新运行状态','一键清临时缓存','主端管理') }
$gbw=[int](($script:contentW-32)/3); $gbh=48; $ggap=16; $growH=76
$script:expandedGroup = '直播开播'
$script:groupHeaders = [ordered]@{}
$script:groupPanels = [ordered]@{}
$script:groupHeights = [ordered]@{}
$script:groupIconNames = @{}

function Get-RepresentativeIcon($appName) {
  try {
    $app = $config.apps | Where-Object { $_.name -eq $appName } | Select-Object -First 1
    if (-not $app -or -not $app.path -or -not (Test-Path $app.path)) { return $null }
    $target = $app.path
    if ($target -like '*.lnk') {
      try {
        $shell = New-Object -ComObject WScript.Shell
        $sc = $shell.CreateShortcut($target)
        if ($sc.TargetPath -and (Test-Path $sc.TargetPath)) { $target = $sc.TargetPath }
      } catch {}
    }
    $ico = [System.Drawing.Icon]::ExtractAssociatedIcon($target)
    if ($ico) { return $ico.ToBitmap() }
  } catch {}
  return $null
}
$script:iconCache = @{}
$script:repIconQueue = New-Object System.Collections.Queue
foreach ($g in $groups) {
  $script:groupIconNames[$g.title] = $g.icons
  foreach ($n in $g.icons) { if (-not $script:iconCache.ContainsKey($n)) { $script:iconCache[$n] = $null; $script:repIconQueue.Enqueue($n) } }
}
function Start-RepIconLoader {
  # 分类小图标界面出来后再一个个加载，先用首字小框占位
  if ($script:repIconTimer) { return }
  $script:repIconTimer = New-Object System.Windows.Forms.Timer
  $script:repIconTimer.Interval = 90
  $script:repIconTimer.Add_Tick({
    if ($script:repIconQueue.Count -eq 0) { $script:repIconTimer.Stop(); $script:repIconTimer.Dispose(); $script:repIconTimer = $null; return }
    $n = $script:repIconQueue.Dequeue()
    try { $script:iconCache[$n] = Get-RepresentativeIcon $n } catch {}
    foreach ($title in @($script:groupHeaders.Keys)) {
      if ($script:groupIconNames[$title] -contains $n) { $script:groupHeaders[$title].Invalidate() }
    }
  })
  $script:repIconTimer.Start()
}

$script:catBorderPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(150,165,205), 1)
$script:catBoxBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(24,30,52))
$script:catLetterBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
$script:catLetterFont = New-Object System.Drawing.Font('Microsoft YaHei UI', 12, [System.Drawing.FontStyle]::Bold)
$script:catFmt = New-Object System.Drawing.StringFormat
$script:catFmt.Alignment = 'Center'; $script:catFmt.LineAlignment = 'Center'
$catW = [int](($script:contentW-48)/9); $catGap = 6; $catY = 164; $catH = 68
$script:panelY = 244
$catIndex = 0
foreach ($g in $groups) {
  $hb = New-Object System.Windows.Forms.Button
  $hb.Text = $g.title
  $hb.Tag = $g.title
  $hb.Size = New-Object System.Drawing.Size($catW, $catH)
  $hb.Location = New-Object System.Drawing.Point((24 + $catIndex*($catW+$catGap)), $catY)
  $hb.BackColor = [System.Drawing.Color]::FromArgb(38,48,82)
  $hb.ForeColor = [System.Drawing.Color]::FromArgb(230,235,255)
  $hb.FlatStyle = 'Flat'
  $hb.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(90,105,150)
  $hb.FlatAppearance.BorderSize = 1
  if (-not $script:catFont) { $script:catFont = New-Object System.Drawing.Font('Microsoft YaHei UI', 13, [System.Drawing.FontStyle]::Bold) }
  $hb.Font = $script:catFont
  $hb.TextAlign = 'TopCenter'
  $hb.Padding = New-Object System.Windows.Forms.Padding(0,6,0,0)
  $hb.Add_MouseEnter({
    param($sender,$e)
    # 悬停稍等一下再切换，鼠标扫过去不来回重画
    $script:hoverPendingGroup = $sender.Tag
    if (-not $script:hoverTimer) {
      $script:hoverTimer = New-Object System.Windows.Forms.Timer
      $script:hoverTimer.Interval = 140
      $script:hoverTimer.Add_Tick({
        $script:hoverTimer.Stop()
        $target = $script:hoverPendingGroup
        if ($target -and $script:expandedGroup -ne $target) {
          $script:expandedGroup = $target
          Update-GroupLayout
          if ($target -eq '运行中' -and ((Get-Date) - $script:lastRefreshAt).TotalSeconds -gt 5) { Refresh-Status }
        }
      })
    }
    $script:hoverTimer.Stop(); $script:hoverTimer.Start()
  })
  $hb.Add_Click({
    param($sender,$e)
    $script:expandedGroup = $sender.Tag
    Update-GroupLayout
    if ($sender.Tag -eq '运行中' -and ((Get-Date) - $script:lastRefreshAt).TotalSeconds -gt 5) { Refresh-Status }
  })
  $hb.Add_Paint({
    param($sender,$e)
    $names = $script:groupIconNames[$sender.Tag]
    if (-not $names) { return }
    $box = 26; $gap = 8
    $totalW = $names.Count*$box + ($names.Count-1)*$gap
    $startX = [int](($sender.Width - $totalW)/2)
    $startY = $sender.Height - $box - 8
    $borderPen = $script:catBorderPen
    $boxBrush = $script:catBoxBrush
    $letterBrush = $script:catLetterBrush
    $letterFont = $script:catLetterFont
    $fmt = $script:catFmt
    for ($i=0; $i -lt $names.Count; $i++) {
      $x = $startX + $i*($box+$gap)
      $rect = New-Object System.Drawing.Rectangle($x, $startY, $box, $box)
      $e.Graphics.FillRectangle($boxBrush, $rect)
      $e.Graphics.DrawRectangle($borderPen, $rect)
      $bmp = $script:iconCache[$names[$i]]
      if ($bmp) {
        $e.Graphics.DrawImage($bmp, ($x+3), ($startY+3), ($box-6), ($box-6))
      } else {
        $letter = $names[$i].Substring(0,1)
        $e.Graphics.DrawString($letter, $letterFont, $letterBrush, (New-Object System.Drawing.RectangleF($x, $startY, $box, $box)), $fmt)
      }
    }
  })
  $form.Controls.Add($hb)
  $script:groupHeaders[$g.title] = $hb
  $catIndex++
  $rows = [math]::Ceiling($g.items.Count/3)
  $panel = New-Object System.Windows.Forms.Panel
  $panel.Size = New-Object System.Drawing.Size($script:contentW, ([math]::Max(1,$rows)*$growH))
  $panel.Location = New-Object System.Drawing.Point(24, $script:panelY)
  $panel.BackColor = $form.BackColor
  $panel.Visible = ($g.title -eq $script:expandedGroup)
  $form.Controls.Add($panel)
  $script:groupPanels[$g.title] = $panel
  $script:groupHeights[$g.title] = [math]::Max(1,$rows)*$growH
  $script:currentPanel = $panel
  for ($i=0; $i -lt $g.items.Count; $i++) {
    $item = $g.items[$i]
    $col = $i % 3; $row = [math]::Floor($i/3)
    $bx = $col*($gbw+$ggap); $by = $row*$growH
    $app = $config.apps | Where-Object { $_.name -eq $item } | Select-Object -First 1
    if ($app) {
      Add-AppButton $app $bx $by $gbw $gbh
    } else {
      Add-GroupedActionButton $item $bx $by $gbw $gbh | Out-Null
    }
  }
  $script:currentPanel = $null
}

# 系统工具：单独标题区放最底下，按钮常显
$script:systemHeader = New-Object System.Windows.Forms.Label
$script:systemHeader.Text = '系统工具'
$script:systemHeader.Size = New-Object System.Drawing.Size($script:contentW, 40)
$script:systemHeader.BackColor = [System.Drawing.Color]::FromArgb(38,48,82)
$script:systemHeader.ForeColor = [System.Drawing.Color]::White
$script:systemHeader.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 15, [System.Drawing.FontStyle]::Bold)
$script:systemHeader.TextAlign = 'MiddleLeft'
$script:systemHeader.Padding = New-Object System.Windows.Forms.Padding(14,0,0,0)
$form.Controls.Add($script:systemHeader)
$sysRows = [math]::Ceiling($systemGroup.items.Count/3)
$script:systemPanel = New-Object System.Windows.Forms.Panel
$script:systemPanel.Size = New-Object System.Drawing.Size($script:contentW, ($sysRows*$growH))
$form.Controls.Add($script:systemPanel)
$script:systemHeight = $sysRows*$growH
$script:currentPanel = $script:systemPanel
for ($i=0; $i -lt $systemGroup.items.Count; $i++) {
  $item = $systemGroup.items[$i]
  $col = $i % 3; $row = [math]::Floor($i/3)
  $bx = $col*($gbw+$ggap); $by = $row*$growH
  $app = $config.apps | Where-Object { $_.name -eq $item } | Select-Object -First 1
  if ($app) {
    Add-AppButton $app $bx $by $gbw $gbh
  } else {
    Add-GroupedActionButton $item $bx $by $gbw $gbh | Out-Null
  }
}
$script:currentPanel = $null

function Update-GroupLayout {
  $prev = $script:prevExpandedGroup
  $form.SuspendLayout()
  try {
    foreach ($gTitle in $script:groupHeaders.Keys) {
      $hb = $script:groupHeaders[$gTitle]
      $panel = $script:groupPanels[$gTitle]
      $open = ($script:expandedGroup -eq $gTitle)
      if ($gTitle -eq $script:expandedGroup -or $gTitle -eq $prev -or $null -eq $prev) {
        if ($open) {
          $hb.BackColor = [System.Drawing.Color]::FromArgb(55,110,200)
          $hb.ForeColor = [System.Drawing.Color]::White
          $hb.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(140,190,255)
          $hb.FlatAppearance.BorderSize = 2
        } else {
          $hb.BackColor = [System.Drawing.Color]::FromArgb(38,48,82)
          $hb.ForeColor = [System.Drawing.Color]::FromArgb(230,235,255)
          $hb.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(90,105,150)
          $hb.FlatAppearance.BorderSize = 1
        }
        $hb.Invalidate()
      }
      if ($panel.Location.X -ne 24 -or $panel.Location.Y -ne $script:panelY) {
        $panel.Location = New-Object System.Drawing.Point(24, $script:panelY)
      }
      if ($panel.Visible -ne $open) { $panel.Visible = $open }
      if ($open) { $panel.BringToFront() }
    }
    $openH = 0
    if ($script:groupHeights.Contains($script:expandedGroup)) { $openH = $script:groupHeights[$script:expandedGroup] }
    $y = $script:panelY + $openH + 12
    if ($script:systemHeader -and $script:systemHeader.Location.Y -ne $y) { $script:systemHeader.Location = New-Object System.Drawing.Point(24, $y) }
    $y += 46
    if ($script:systemPanel -and $script:systemPanel.Location.Y -ne $y) { $script:systemPanel.Location = New-Object System.Drawing.Point(24, $y) }
    $y += $script:systemHeight + 8
    $script:notesTop = $y
    if ($script:memoPanel -and $script:memoPanel.Location.Y -ne ($y+16)) { $script:memoPanel.Location = New-Object System.Drawing.Point(24, ($y+16)) }
    $form.AutoScrollMinSize = New-Object System.Drawing.Size($form.ClientSize.Width, ($y + 16 + 980 + 24))
    # 分类、标题、一键开播永远在最上面，不被软件面板压住
    foreach ($title2 in $script:groupHeaders.Keys) { $script:groupHeaders[$title2].BringToFront() }
    if ($title -is [System.Windows.Forms.Control]) { $title.BringToFront() }; $hint.BringToFront(); $bigBtn.BringToFront(); $stepLabel.BringToFront()
  } finally {
    $form.ResumeLayout($false)
  }
  $script:prevExpandedGroup = $script:expandedGroup
}Update-GroupLayout
$y2 = $script:notesTop

# 参数备忘（结构化选择面板）
$script:memoPanel = New-Object System.Windows.Forms.Panel
$script:memoPanel.Size = New-Object System.Drawing.Size($script:contentW, 980)
$script:memoPanel.BackColor = [System.Drawing.Color]::FromArgb(24,30,52)
$form.Controls.Add($script:memoPanel)

$memoTitle = New-Object System.Windows.Forms.Label
$memoTitle.Text = '团播参数备忘（选参数，下面实时给建议）'
$memoTitle.Location = New-Object System.Drawing.Point(16, 10)
$memoTitle.AutoSize = $true
$memoTitle.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 15, [System.Drawing.FontStyle]::Bold)
$script:memoPanel.Controls.Add($memoTitle)

$script:memoCombos = @{}
$script:cameraModels = @{
  '索尼' = @('A7M4','A7M3','A7C','A7C II','A7S3','ZV-E10','FX3','FX30')
  '佳能' = @('EOS R6 Mark II','EOS R6','EOS R5','EOS R8','EOS R50','EOS R10')
  '尼康' = @('Z6 III','Z6 II','Z7 II','Z8','Zf','Z30','Z50')
  '松下' = @('S5 II','S5 IIX','S5','GH6','GH7','G100D')
  '富士' = @('X-H2S','X-H2','X-T5','X-S20','X100VI','GFX100 II')
  '其他' = @('其他型号')
}
function Add-MemoCombo($name, $label, $x, $y, $items, $default) {
  $lb = New-Object System.Windows.Forms.Label
  $lb.Text = $label
  $lb.Location = New-Object System.Drawing.Point($x, ($y+4))
  $lb.Size = New-Object System.Drawing.Size((SX 92), 26)
  $lb.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 12)
  $script:memoPanel.Controls.Add($lb)
  $cb = New-Object System.Windows.Forms.ComboBox
  $cb.Location = New-Object System.Drawing.Point(($x+(SX 96)), $y)
  $cb.Size = New-Object System.Drawing.Size((SX 200), 30)
  $cb.DropDownStyle = 'DropDownList'
  $cb.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 12)
  foreach ($it in $items) { [void]$cb.Items.Add($it) }
  if ($items -contains $default) { $cb.SelectedItem = $default } else { $cb.SelectedIndex = 0 }
  $script:memoPanel.Controls.Add($cb)
  $script:memoCombos[$name] = $cb
  return $cb
}
function Add-MemoSection($text, $x, $y) {
  $lb = New-Object System.Windows.Forms.Label
  $lb.Text = $text
  $lb.Location = New-Object System.Drawing.Point($x, $y)
  $lb.AutoSize = $true
  $lb.ForeColor = [System.Drawing.Color]::FromArgb(140,190,255)
  $lb.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 14, [System.Drawing.FontStyle]::Bold)
  $script:memoPanel.Controls.Add($lb)
}
# 已保存的选择（config.json 里的 memo，没有就用默认值）
$memoSaved = $null
if ($config.PSObject.Properties['memo']) { $memoSaved = $config.memo }
function Get-MemoSaved($name, $fallback) {
  if ($memoSaved -and $memoSaved.PSObject.Properties[$name] -and $memoSaved.$name) { return [string]$memoSaved.$name }
  return $fallback
}

Add-MemoSection '面光' 16 52
Add-MemoCombo 'kelvin' '色温' 16 88 @('3200K','4000K','4500K','5000K','5600K','6500K') (Get-MemoSaved 'kelvin' '5600K') | Out-Null
Add-MemoCombo 'lights' '面光灯数' 16 130 @('1盏','2盏','3盏','4盏','5盏','6盏以上') (Get-MemoSaved 'lights' '4盏') | Out-Null
Add-MemoSection '平台' 16 186
Add-MemoCombo 'platform' '直播平台' 16 222 @('抖音','快手','视频号') (Get-MemoSaved 'platform' '抖音') | Out-Null

Add-MemoSection '机位' (SX 430) 52
Add-MemoCombo 'brand' '相机品牌' (SX 430) 88 @('索尼','佳能','尼康','松下','富士','其他') (Get-MemoSaved 'brand' '索尼') | Out-Null
$brandNow = $script:memoCombos['brand'].SelectedItem
Add-MemoCombo 'model' '相机型号' (SX 430) 130 $script:cameraModels[$brandNow] (Get-MemoSaved 'model' 'A7M4') | Out-Null
Add-MemoCombo 'distance' '相机距离' (SX 430) 172 @('1.5米','2米','2.5米','3米','3.5米','4米','5米以上') (Get-MemoSaved 'distance' '3米') | Out-Null
Add-MemoCombo 'focal' '焦段' (SX 430) 214 @('16mm','24mm','28mm','35mm','50mm','70mm','85mm') (Get-MemoSaved 'focal' '35mm') | Out-Null
Add-MemoCombo 'people' '人数' (SX 430) 256 @('1人','2人','3人','4人','5人','6人','7人以上') (Get-MemoSaved 'people' '5人') | Out-Null
Add-MemoCombo 'layout' '排法' (SX 430) 298 @('横排','竖排') (Get-MemoSaved 'layout' '横排') | Out-Null

Add-MemoSection '采集' (SX 844) 52
Add-MemoCombo 'capture' '采集分辨率' (SX 844) 88 @('4K','2K','1080P','720P') (Get-MemoSaved 'capture' '4K') | Out-Null
Add-MemoCombo 'fps' '帧率' (SX 844) 130 @('24帧','25帧','30帧','50帧','60帧') (Get-MemoSaved 'fps' '30帧') | Out-Null
Add-MemoCombo 'stream' '推流分辨率' (SX 844) 172 @('4K','2K','1080P','720P') (Get-MemoSaved 'stream' '2K') | Out-Null

$script:hwSummary = ''
$script:hwLevel = 1
function Read-HardwareSummary {
  # 后台读硬件，不堵界面；读完再更新备忘建议
  if ($script:hwBusy) { return }
  $script:hwBusy = $true
  try {
    $script:hwPS = [powershell]::Create()
    [void]$script:hwPS.AddScript({
      $cpu = Get-CimInstance Win32_Processor -ErrorAction SilentlyContinue | Select-Object -First 1
      $gpu = Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue | Sort-Object AdapterRAM -Descending | Select-Object -First 1
      $mem = @(Get-CimInstance Win32_PhysicalMemory -ErrorAction SilentlyContinue)
      $memTotal = 0; foreach ($s in $mem) { $memTotal += [int64]$s.Capacity }
      $memGb = [math]::Round($memTotal/1GB)
      $gpuName = '未知显卡'; $vramGb = 0
      if ($gpu) {
        $gpuName = $gpu.Name
        if ($gpu.AdapterRAM -and $gpu.AdapterRAM -gt 0) { $vramGb = [math]::Round($gpu.AdapterRAM/1GB) }
      }
      $cpuName = '未知处理器'; if ($cpu) { $cpuName = $cpu.Name }
      $level = 1
      if ($gpuName -match 'RTX\s?(40|50)\d\d|RTX\s?30[7-9]\d|RX\s?7\d\d\d') { $level = 2 }
      elseif ($gpuName -match 'RTX|GTX\s?16|RX\s?[56]') { $level = 1 }
      else { $level = 0 }
      if ($memGb -lt 16 -and $level -gt 0) { $level = 1 }
      return [pscustomobject]@{ summary = "$gpuName（显存约${vramGb}GB）/ $cpuName / 内存${memGb}GB"; level = $level }
    })
    $script:hwHandle = $script:hwPS.BeginInvoke()
  } catch { $script:hwBusy = $false; return }
  if (-not $script:hwPollTimer) {
    $script:hwPollTimer = New-Object System.Windows.Forms.Timer
    $script:hwPollTimer.Interval = 120
    $script:hwPollTimer.Add_Tick({
      if (-not $script:hwHandle -or -not $script:hwHandle.IsCompleted) { return }
      $script:hwPollTimer.Stop()
      try {
        $res = @($script:hwPS.EndInvoke($script:hwHandle)) | Select-Object -First 1
        if ($res) { $script:hwSummary = [string]$res.summary; $script:hwLevel = [int]$res.level }
      } catch { $script:hwSummary = '硬件读取失败'; $script:hwLevel = 1 }
      try { $script:hwPS.Dispose() } catch {}
      $script:hwPS = $null; $script:hwHandle = $null; $script:hwBusy = $false
      Update-MemoAdvice
    })
  }
  $script:hwPollTimer.Start()
}

function Get-MemoAdviceSections {
  $k = $script:memoCombos['kelvin'].SelectedItem
  $lights = $script:memoCombos['lights'].SelectedItem
  $brand = $script:memoCombos['brand'].SelectedItem
  $model = $script:memoCombos['model'].SelectedItem
  $dist = $script:memoCombos['distance'].SelectedItem
  $focal = $script:memoCombos['focal'].SelectedItem
  $people = $script:memoCombos['people'].SelectedItem
  $layout = $script:memoCombos['layout'].SelectedItem
  $cap = $script:memoCombos['capture'].SelectedItem
  $fps = $script:memoCombos['fps'].SelectedItem
  $stream = $script:memoCombos['stream'].SelectedItem
  $platform = $script:memoCombos['platform'].SelectedItem
  $distNum = 3.0; [void][double]::TryParse(($dist -replace '[^0-9.]',''), [ref]$distNum)
  $focalNum = 35; [void][int]::TryParse(($focal -replace '[^0-9]',''), [ref]$focalNum)
  $peopleNum = 5; [void][int]::TryParse(($people -replace '[^0-9]',''), [ref]$peopleNum)
  $fpsNum = 30; [void][int]::TryParse(($fps -replace '[^0-9]',''), [ref]$fpsNum)

  $light = @()
  $light += "色温 $k，面光 $lights。"
  $light += "相机白平衡手动设 $k。"
  $light += '白平衡和面光一致，肤色才不偏。'
  if ($k -eq '5600K') { $light += '5600K 是日光标准。'; $light += '通透感最好，团播首选。' }
  elseif ($k -eq '3200K' -or $k -eq '4000K') { $light += '色温偏暖，画面容易发黄。'; $light += '背景灯也要统一暖色。'; $light += '不然脸和背景是两个色。' }
  elseif ($k -eq '6500K') { $light += '色温偏冷，画面容易发青。'; $light += '肤色容易显灰。'; $light += '建议降到 5600K。' }
  else { $light += '这个色温可以用。'; $light += '所有灯尽量统一成同一个色温。' }
  if ($lights -eq '1盏' -or $lights -eq '2盏') { $light += '面光偏少，两边的人容易暗。'; $light += '至少用 3 盏，主光辅光分开。' }
  else { $light += '主光最亮，辅光压一档。'; $light += '背景灯压到人脸亮度的六七成。'; $light += '人物才跳得出来，画面才通透。' }
  $light += '脸别打过曝，额头鼻尖别发白。'

  $pos = @()
  $pos += "$brand $model，距离 $dist。"
  $pos += "焦段 $focal，$people$layout。"
  if ($brand -eq '索尼') { $pos += '索尼用 M 档。'; $pos += '快门 1/60，光圈 f/4。'; $pos += 'ISO 压在 100-400。'; $pos += '创意外观用 ST，最通透。' }
  else { $pos += '用 M 档，快门 1/60。'; $pos += '光圈 f/4 上下。'; $pos += 'ISO 尽量压低，噪点才少。'; $pos += '白平衡手动，跟面光走。' }
  if ($peopleNum -ge 5 -and $distNum -le 2) { $pos += '距离太近了。'; $pos += '5 人以上 2 米只能用广角。'; $pos += '边上的人脸会变形。'; $pos += '退到 3-4 米，焦段约 35mm。' }
  elseif ($peopleNum -ge 5 -and $distNum -ge 3 -and $focalNum -ge 28 -and $focalNum -le 50) { $pos += '距离和焦段搭配合理。'; $pos += '5 人横排能装下，变形小。' }
  if ($focalNum -le 24) { $pos += '焦段偏广，边缘拉伸明显。'; $pos += '主播站位别贴边。' }
  if ($layout -eq '竖排') { $pos += '竖排注意上下留白。'; $pos += '头顶别贴边，脚下留一点。' }
  else { $pos += '横排两边各留一点空。'; $pos += '对焦锁中间主播的眼睛。' }

  $capLines = @()
  $capLines += "采集 $cap、$fps。"
  $capLines += "推流 $stream，平台 $platform。"
  if ($script:hwSummary) { $capLines += "当前硬件：$($script:hwSummary)" }
  $load = 0
  if ($cap -eq '4K') { $load += 2 } elseif ($cap -eq '2K') { $load += 1 }
  if ($fpsNum -ge 50) { $load += 2 } elseif ($fpsNum -ge 30) { $load += 1 }
  if ($stream -eq '4K') { $load += 2 } elseif ($stream -eq '2K') { $load += 1 }
  if ($script:hwLevel -ge 2) {
    if ($load -ge 5) { $capLines += '这台机器能跑。'; $capLines += '但采集加推流都拉满会吃力。'; $capLines += '直播时关掉占显卡的软件。'; $capLines += 'OBS 用 NVENC 硬件编码。' }
    else { $capLines += '这台机器跑这个组合没问题。'; $capLines += 'OBS 编码器选 NVENC。'; $capLines += '画质和流畅都稳。' }
  } elseif ($script:hwLevel -eq 1) {
    if ($load -ge 4) { $capLines += '这台机器跑这个组合偏吃力。'; $capLines += '建议采集降一档。'; $capLines += '或帧率降到 30。'; $capLines += '推流 1080P 更稳。' }
    else { $capLines += '这台机器跑这个组合可以。'; $capLines += 'OBS 用硬件编码。' }
  } else {
    $capLines += '这台机器性能偏弱。'
    $capLines += '建议采集 1080P、30 帧。'
    $capLines += '推流 1080P。'
    $capLines += '先保流畅，不掉帧。'
  }
  if ($cap -eq '4K' -and $stream -eq '1080P') { $capLines += '采集 4K 推流 1080P 是好搭配。'; $capLines += '画面锐，带宽压力小。' }
  $capLines += "$platform 单独存一套参数。"
  $capLines += '三平台别共用一套。'

  $order = @(
    '1 先灯光：面光分主辅，背景灯压到六七成。',
    '2 后相机：白平衡、曝光、创意外观 ST。',
    '3 后 OBS：采集、编码、推流。',
    '4 再美颜：前面调完，再小步加美颜。',
    '记住：先关美颜调光和相机。'
  )
  return [ordered]@{ '面光'=$light; '机位'=$pos; '采集'=$capLines; '顺序'=$order }
}
function Get-MemoAdvice {
  $sec = Get-MemoAdviceSections
  $parts = @()
  foreach ($name in $sec.Keys) {
    $parts += "【$name】"
    $parts += ($sec[$name] -join "`r`n")
    $parts += ''
  }
  return ($parts -join "`r`n").Trim()
}
function Get-MemoText {
  $head = @(
    '团播参数备忘'
    "平台：$($script:memoCombos['platform'].SelectedItem)"
    "面光：色温 $($script:memoCombos['kelvin'].SelectedItem)，面光 $($script:memoCombos['lights'].SelectedItem)"
    "机位：$($script:memoCombos['brand'].SelectedItem) $($script:memoCombos['model'].SelectedItem)，距离 $($script:memoCombos['distance'].SelectedItem)，焦段 $($script:memoCombos['focal'].SelectedItem)，$($script:memoCombos['people'].SelectedItem) $($script:memoCombos['layout'].SelectedItem)"
    "采集：$($script:memoCombos['capture'].SelectedItem) $($script:memoCombos['fps'].SelectedItem)，推流 $($script:memoCombos['stream'].SelectedItem)"
    ''
    '建议：'
  )
  return (($head -join "`r`n") + "`r`n" + (Get-MemoAdvice))
}
function Save-MemoSelections {
  $memo = [ordered]@{}
  foreach ($name in $script:memoCombos.Keys) { $memo[$name] = [string]$script:memoCombos[$name].SelectedItem }
  if ($config.PSObject.Properties['memo']) { $config.memo = $memo }
  else { $config | Add-Member -NotePropertyName memo -NotePropertyValue $memo }
  $config.notes = Get-MemoText
  Save-Config $config
}

$script:memoAdviceLabels = @{}
function Add-MemoAdviceBox($key, $title, $x, $y, $w, $h, $border, $bg, $titleColor) {
  $outer = New-Object System.Windows.Forms.Panel
  $outer.Location = New-Object System.Drawing.Point($x,$y)
  $outer.Size = New-Object System.Drawing.Size($w,$h)
  $outer.BackColor = $border
  $inner = New-Object System.Windows.Forms.Panel
  $inner.Location = New-Object System.Drawing.Point(5,5)
  $inner.Size = New-Object System.Drawing.Size(($w-10),($h-10))
  $inner.BackColor = $bg
  $outer.Controls.Add($inner)
  $tl = New-Object System.Windows.Forms.Label
  $tl.Text = $title
  $tl.Location = New-Object System.Drawing.Point(14,10)
  $tl.AutoSize = $true
  $tl.ForeColor = $titleColor
  $tl.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 18, [System.Drawing.FontStyle]::Bold)
  $inner.Controls.Add($tl)
  $bl = New-Object System.Windows.Forms.Label
  $bl.Location = New-Object System.Drawing.Point(14,52)
  $bl.Size = New-Object System.Drawing.Size(($w-38),($h-66))
  $bl.ForeColor = [System.Drawing.Color]::White
  $bl.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 14)
  $inner.Controls.Add($bl)
  $script:memoPanel.Controls.Add($outer)
  $script:memoAdviceLabels[$key] = $bl
}
Add-MemoAdviceBox '面光' '【面光建议】' 16 348 (SX 400) 316 ([System.Drawing.Color]::FromArgb(255,190,60)) ([System.Drawing.Color]::FromArgb(92,62,10)) ([System.Drawing.Color]::FromArgb(255,214,100))
Add-MemoAdviceBox '机位' '【机位建议】' (SX 430) 348 (SX 400) 316 ([System.Drawing.Color]::FromArgb(90,180,255)) ([System.Drawing.Color]::FromArgb(16,52,92)) ([System.Drawing.Color]::FromArgb(160,220,255))
Add-MemoAdviceBox '采集' '【采集建议】' (SX 844) 348 (SX 372) 316 ([System.Drawing.Color]::FromArgb(80,230,140)) ([System.Drawing.Color]::FromArgb(14,70,48)) ([System.Drawing.Color]::FromArgb(150,255,195))
Add-MemoAdviceBox '顺序' '【调试顺序】' 16 680 ($script:contentW-32) 168 ([System.Drawing.Color]::FromArgb(200,140,255)) ([System.Drawing.Color]::FromArgb(62,34,92)) ([System.Drawing.Color]::FromArgb(225,190,255))

function Update-MemoAdvice {
  $sec = Get-MemoAdviceSections
  foreach ($name in $sec.Keys) {
    if ($script:memoAdviceLabels.ContainsKey($name)) {
      $script:memoAdviceLabels[$name].Text = ($sec[$name] -join "`r`n")
    }
  }
}
foreach ($name in @($script:memoCombos.Keys)) {
  if ($name -eq 'brand') { continue }
  $script:memoCombos[$name].Add_SelectedIndexChanged({ Update-MemoAdvice })
}
$script:memoCombos['brand'].Add_SelectedIndexChanged({
  $b = $script:memoCombos['brand'].SelectedItem
  $modelCb = $script:memoCombos['model']
  $modelCb.Items.Clear()
  foreach ($m in $script:cameraModels[$b]) { [void]$modelCb.Items.Add($m) }
  $modelCb.SelectedIndex = 0
  Update-MemoAdvice
})

$copyMemoBtn = New-Object System.Windows.Forms.Button
$copyMemoBtn.Text = '复制备忘'
$copyMemoBtn.Location = New-Object System.Drawing.Point(16, 864)
$copyMemoBtn.Size = New-Object System.Drawing.Size(200, 52)
$copyMemoBtn.BackColor = [System.Drawing.Color]::FromArgb(55,110,200)
$copyMemoBtn.ForeColor = [System.Drawing.Color]::White
$copyMemoBtn.FlatStyle = 'Flat'
$copyMemoBtn.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 14, [System.Drawing.FontStyle]::Bold)
$copyMemoBtn.Add_Click({
  Save-MemoSelections
  [System.Windows.Forms.Clipboard]::SetText((Get-MemoText))
  [System.Windows.Forms.MessageBox]::Show('备忘已复制到剪贴板，可以粘贴发给别人了。', '团播参数备忘') | Out-Null
})
$script:memoPanel.Controls.Add($copyMemoBtn)

$saveMemoBtn = New-Object System.Windows.Forms.Button
$saveMemoBtn.Text = '保存到文件'
$saveMemoBtn.Location = New-Object System.Drawing.Point(232, 864)
$saveMemoBtn.Size = New-Object System.Drawing.Size(200, 52)
$saveMemoBtn.BackColor = [System.Drawing.Color]::FromArgb(38,48,82)
$saveMemoBtn.ForeColor = [System.Drawing.Color]::White
$saveMemoBtn.FlatStyle = 'Flat'
$saveMemoBtn.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 14, [System.Drawing.FontStyle]::Bold)
$saveMemoBtn.Add_Click({
  Save-MemoSelections
  $dlg = New-Object System.Windows.Forms.SaveFileDialog
  $dlg.Title = '保存团播参数备忘'
  $dlg.Filter = '文本文件 (*.txt)|*.txt'
  $dlg.FileName = '团播参数备忘.txt'
  if ($dlg.ShowDialog() -eq 'OK') {
    (Get-MemoText) | Out-File $dlg.FileName -Encoding UTF8
    [System.Windows.Forms.MessageBox]::Show("已保存到：$($dlg.FileName)", '团播参数备忘') | Out-Null
  }
})
$script:memoPanel.Controls.Add($saveMemoBtn)

$memoHint = New-Object System.Windows.Forms.Label
$memoHint.Text = '保存说明：选择会自动记在工作台的 config.json 里，下次打开还是这些；「复制备忘」复制到剪贴板发给别人；「保存到文件」自己选位置存 txt。'
$memoHint.Location = New-Object System.Drawing.Point(448, 872)
$memoHint.Size = New-Object System.Drawing.Size(($script:contentW-464), 56)
$memoHint.ForeColor = [System.Drawing.Color]::FromArgb(170,180,210)
$memoHint.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 11)
$script:memoPanel.Controls.Add($memoHint)

Update-MemoAdvice
$form.Add_Shown({
  # 先让界面完整出来，再后台查进程、补图标、读硬件
  $script:startTimer = New-Object System.Windows.Forms.Timer
  $script:startTimer.Interval = 500
  $script:startTimer.Add_Tick({
    $script:startTimer.Stop(); $script:startTimer.Dispose()
    Refresh-Status $true
    Start-RepIconLoader
  })
  $script:startTimer.Start()
  $script:hwTimer = New-Object System.Windows.Forms.Timer
  $script:hwTimer.Interval = 1800
  $script:hwTimer.Add_Tick({
    $script:hwTimer.Stop(); $script:hwTimer.Dispose()
    Read-HardwareSummary
  })
  $script:hwTimer.Start()
})
function Set-DoubleBuffered($ctrl) {
  try {
    $prop = $ctrl.GetType().GetProperty('DoubleBuffered', [System.Reflection.BindingFlags]'Instance,NonPublic')
    if ($prop) { $prop.SetValue($ctrl, $true, $null) }
  } catch {}
}
Set-DoubleBuffered $form
foreach ($p in $script:groupPanels.Values) { Set-DoubleBuffered $p }
Set-DoubleBuffered $script:systemPanel
Set-DoubleBuffered $script:memoPanel
Update-GroupLayout

$form.Add_FormClosing({
  Save-MemoSelections
})

$timer = New-Object System.Windows.Forms.Timer
$timer.Interval = 10000
$timer.Add_Tick({ if ($form.WindowState -ne 'Minimized') { Refresh-Status } })
$timer.Start()

$form.ResumeLayout($true)
$form.Add_Shown({ Start-Checkin })
# 每次打开先登录：左主端右客端，登录成功才进主界面；关掉登录就不打开
$script:loggedIn=$false
try { ('login start ' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss')) | Out-File (Join-Path $scriptDir 'start.log') -Encoding UTF8 -Append } catch {}
if(-not (Show-CheckinSetup)){ try { 'login closed without ok' | Out-File (Join-Path $scriptDir 'start.log') -Encoding UTF8 -Append } catch {}; exit }
# 客端系统工具不显示主端管理，只有主端有
if(-not ($config.PSObject.Properties['isMaster'] -and $config.isMaster)){
  foreach($c in @($script:systemPanel.Controls)){ if($c.Text -eq '主端管理'){ $c.Visible=$false } }
  $script:systemHeight = 3*$growH
  $script:systemPanel.Size = New-Object System.Drawing.Size($script:contentW, $script:systemHeight)
  Update-GroupLayout
}
# 右下角托盘图标
try {
  $script:trayIcon = New-Object System.Windows.Forms.NotifyIcon
  $icoPath2 = Get-WorkbenchIconPath
  if ($icoPath2) { $script:trayIcon.Icon = New-Object System.Drawing.Icon($icoPath2) }
  else { $script:trayIcon.Icon = [System.Drawing.SystemIcons]::Application }
  $script:trayIcon.Text = "蛋抱工作台 v$script:WorkbenchVersion"
  $script:trayIcon.Visible = $true
  $trayMenu = New-Object System.Windows.Forms.ContextMenuStrip
  $openItem = $trayMenu.Items.Add('打开工作台')
  $openItem.Add_Click({ $form.WindowState='Normal'; $form.Show(); $form.Activate(); $form.BringToFront() })
  $exitItem = $trayMenu.Items.Add('退出工作台')
  $exitItem.Add_Click({ $script:trayIcon.Visible=$false; $form.Close() })
  $script:trayIcon.ContextMenuStrip = $trayMenu
  $script:trayIcon.Add_DoubleClick({ $form.WindowState='Normal'; $form.Show(); $form.Activate(); $form.BringToFront() })
  $form.Add_FormClosing({ try { $script:trayIcon.Visible=$false; $script:trayIcon.Dispose() } catch {} })
} catch {}
[System.Windows.Forms.Application]::Run($form)
