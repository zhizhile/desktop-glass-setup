param([switch]$TestLayout)
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
Add-Type @'
using System;
using System.Runtime.InteropServices;
public static class TomatoSticker {
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern IntPtr FindWindow(string cls, string title);
  [DllImport("user32.dll")] static extern IntPtr GetWindow(IntPtr h, uint command);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] static extern bool IsIconic(IntPtr h);
  [DllImport("user32.dll", EntryPoint="GetWindowLongW")] static extern int GetWindowLong(IntPtr h, int index);
  [StructLayout(LayoutKind.Sequential)] struct RECT { public int Left,Top,Right,Bottom; }
  [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr h, out RECT rect);
  [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetClassName(IntPtr h, System.Text.StringBuilder name, int length);
  [DllImport("user32.dll")] static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int w, int hgt, uint flags);
  public static void Anchor(IntPtr h) {
    IntPtr host=FindWindow("Progman",null); if(host==IntPtr.Zero || h==IntPtr.Zero) return;
    IntPtr above=GetWindow(host,3); RECT r;
    while(above!=IntPtr.Zero && above!=h && (!IsWindowVisible(above) || IsIconic(above) ||
      !GetWindowRect(above,out r) || r.Right<=r.Left || r.Bottom<=r.Top)) above=GetWindow(above,3);
    if(above==h) return;
    bool top=above!=IntPtr.Zero && (GetWindowLong(above,-20)&8)!=0;
    SetWindowPos(h,above==IntPtr.Zero || top ? new IntPtr(-2) : above,0,0,0,0,0x0013);
  }
  public static bool DesktopFocused() {
    var name = new System.Text.StringBuilder(256);
    GetClassName(GetForegroundWindow(), name, name.Capacity);
    return name.ToString()=="Progman" || name.ToString()=="WorkerW" || name.ToString()=="SHELLDLL_DefView";
  }
}
'@
[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Title="番茄俱乐部贴纸" Width="270" Height="95" MinWidth="100" MinHeight="45" Left="800" Top="730" WindowStartupLocation="Manual" WindowStyle="None" AllowsTransparency="True" Background="Transparent" ShowInTaskbar="False" ResizeMode="CanResize">
  <Grid Background="Transparent">
    <Image Name="Art" Stretch="Uniform"/>
    <Thumb Name="ResizeHandle" Width="14" Height="14" HorizontalAlignment="Right" VerticalAlignment="Bottom" Cursor="SizeNWSE" ToolTip="拖动调整贴纸大小">
      <Thumb.Template><ControlTemplate TargetType="Thumb"><Border Background="#D9FFF4CE" CornerRadius="3"><TextBlock Text="◢" FontSize="9" Foreground="#744342" HorizontalAlignment="Center"/></Border></ControlTemplate></Thumb.Template>
    </Thumb>
  </Grid>
</Window>
'@
$window=[Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
$image=$window.FindName('Art'); $handle=$window.FindName('ResizeHandle')
$layoutPath=Join-Path $PSScriptRoot '贴纸布局.json'
$script:artPath=Join-Path $PSScriptRoot '番茄俱乐部贴纸.png'
if (-not $TestLayout -and (Test-Path -LiteralPath $layoutPath)) {
  try {
    $saved=Get-Content -LiteralPath $layoutPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($saved.width -ge 100 -and $saved.height -ge 45 -and $saved.width -le 900 -and $saved.height -le 600 -and $saved.left -ge 0 -and $saved.top -ge 0 -and $saved.left -lt [Windows.SystemParameters]::VirtualScreenWidth -and $saved.top -lt [Windows.SystemParameters]::VirtualScreenHeight) {
      $window.Left=$saved.left; $window.Top=$saved.top; $window.Width=$saved.width; $window.Height=$saved.height
    }
    if ($saved.image -and (Test-Path -LiteralPath $saved.image -PathType Leaf)) { $script:artPath=$saved.image }
  } catch { }
}
function Set-Art([string]$path) {
  $bitmap=New-Object System.Windows.Media.Imaging.BitmapImage
  $bitmap.BeginInit(); $bitmap.UriSource=[Uri]$path; $bitmap.CacheOption=[Windows.Media.Imaging.BitmapCacheOption]::OnLoad; $bitmap.EndInit()
  $image.Source=$bitmap; $script:artPath=$path
}
Set-Art $script:artPath
$save=New-Object Windows.Threading.DispatcherTimer
$save.Interval=[TimeSpan]::FromMilliseconds(800)
$save.Add_Tick({ $save.Stop(); try { @{left=$window.Left;top=$window.Top;width=$window.Width;height=$window.Height;image=$script:artPath} | ConvertTo-Json | Set-Content -LiteralPath $layoutPath -Encoding UTF8 } catch {} })
$queue={ if ($window.IsLoaded) { $save.Stop(); $save.Start() } }
$window.Add_LocationChanged($queue); $window.Add_SizeChanged($queue)
$handle.Add_DragDelta({ param($sender,$e) $window.Width=[Math]::Max(100,[Math]::Min(900,$window.Width+$e.HorizontalChange)); $window.Height=[Math]::Max(45,[Math]::Min(600,$window.Height+$e.VerticalChange)) })
$window.Add_MouseLeftButtonDown({ if (-not $handle.IsMouseOver) { $window.DragMove() } })
$menu=New-Object Windows.Controls.ContextMenu
$change=New-Object Windows.Controls.MenuItem; $change.Header='更换贴纸图片…'
$change.Add_Click({ $picker=New-Object Microsoft.Win32.OpenFileDialog; $picker.Filter='图片|*.png;*.jpg;*.jpeg;*.webp'; if ($picker.ShowDialog()) { try { Set-Art $picker.FileName; $save.Stop(); $save.Start() } catch { [Windows.MessageBox]::Show('无法读取这张图片。') | Out-Null } } })
$close=New-Object Windows.Controls.MenuItem; $close.Header='关闭贴纸并取消开机启动'
$close.Add_Click({ $startup=Join-Path ([Environment]::GetFolderPath('Startup')) '番茄俱乐部贴纸.lnk'; if (Test-Path -LiteralPath $startup) { Remove-Item -LiteralPath $startup -Force }; $window.Close() })
[void]$menu.Items.Add($change); [void]$menu.Items.Add($close); $window.ContextMenu=$menu
if ($TestLayout) {
  $old=$window.Width; $handle.RaiseEvent((New-Object Windows.Controls.Primitives.DragDeltaEventArgs 30,20)); if ($window.Width -ne ($old+30)) { throw 'Sticker resize failed.' }; Write-Output 'Sticker resize verified.'; return
}
$timer=New-Object Windows.Threading.DispatcherTimer; $timer.Interval=[TimeSpan]::FromSeconds(2)
$timer.Add_Tick({ if ([TomatoSticker]::DesktopFocused() -and $window.WindowState -eq [Windows.WindowState]::Minimized) { $window.WindowState=[Windows.WindowState]::Normal }; $hwnd=(New-Object Windows.Interop.WindowInteropHelper $window).Handle; [TomatoSticker]::Anchor($hwnd) })
$window.Add_Closed({ $timer.Stop(); $save.Stop() }); $timer.Start(); [void]$window.ShowDialog()
