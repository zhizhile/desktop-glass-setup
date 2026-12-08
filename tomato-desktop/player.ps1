param([string] $PreviewPath, [switch] $TestControls)

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Runtime.WindowsRuntime
Add-Type @"
using System;
using System.Runtime.InteropServices;
public static class TomatoWindow {
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr handle, int command);
    [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int cx, int cy, uint flags);
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr handle, out uint processId);
    [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetClassName(IntPtr handle, System.Text.StringBuilder name, int length);
    [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern IntPtr FindWindow(string className, string windowName);
    [DllImport("user32.dll")] public static extern IntPtr GetWindow(IntPtr handle, uint command);
    [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr handle);
    [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr handle);
    [DllImport("user32.dll", EntryPoint="GetWindowLongW")] public static extern int GetWindowLong(IntPtr handle, int index);
    [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }
    [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr handle, out RECT rect);
    public static void AnchorAboveDesktop(IntPtr handle) {
        IntPtr host = FindWindow("Progman", null);
        if (host == IntPtr.Zero || handle == IntPtr.Zero) return;
        IntPtr above = GetWindow(host, 3); // GW_HWNDPREV: the next window above the desktop
        RECT rect;
        while (above != IntPtr.Zero && above != handle &&
               (!IsWindowVisible(above) || IsIconic(above) || !GetWindowRect(above, out rect) ||
                rect.Right <= rect.Left || rect.Bottom <= rect.Top)) {
            above = GetWindow(above, 3);
        }
        if (above == handle) return;
        bool topmost = above != IntPtr.Zero && (GetWindowLong(above, -20) & 8) != 0;
        IntPtr after = above == IntPtr.Zero || topmost ? new IntPtr(-2) : above;
        SetWindowPos(handle, after, 0, 0, 0, 0, 0x0013);
    }

}
"@
[Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager,Windows.Media.Control,ContentType=WindowsRuntime] | Out-Null
[Windows.Media.Control.GlobalSystemMediaTransportControlsSessionMediaProperties,Windows.Media.Control,ContentType=WindowsRuntime] | Out-Null

$asTask = [System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
    $_.Name -eq 'AsTask' -and $_.IsGenericMethodDefinition -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1'
} | Select-Object -First 1

function Get-AsyncResult($operation, [Type] $resultType) {
    $task = $asTask.MakeGenericMethod($resultType).Invoke($null, @($operation))
    if (-not $task.Wait(1000)) { throw 'Media request timed out' }
    return $task.Result
}

$manager = Get-AsyncResult ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager]::RequestAsync()) ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager])
[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Title="番茄唱片机" Width="360" Height="550" MinWidth="240" MinHeight="290" WindowStyle="None" AllowsTransparency="True" Background="Transparent" ShowInTaskbar="False" Topmost="False" ResizeMode="CanResize" WindowStartupLocation="Manual" Left="410" Top="325">
  <Window.Resources>
    <Style TargetType="Button">
      <Setter Property="Background" Value="#FFE99C"/>
      <Setter Property="Foreground" Value="#35272A"/>
      <Setter Property="BorderBrush" Value="#35272A"/>
      <Setter Property="BorderThickness" Value="1.5"/>
      <Setter Property="FontSize" Value="15"/>
      <Setter Property="FontWeight" Value="Bold"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border Name="ButtonBorder" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="14">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="ButtonBorder" Property="Background" Value="#FFB6A2"/></Trigger>
              <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.45"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
  </Window.Resources>
  <Grid Background="Transparent">
    <Grid.RowDefinitions><RowDefinition Height="*"/><RowDefinition Height="125"/></Grid.RowDefinitions>
    <Image Name="Artwork" Stretch="Uniform"/>
    <Border Grid.Row="1" Background="Transparent" BorderBrush="Transparent" BorderThickness="0" CornerRadius="20" Margin="10,0,10,5">
      <StackPanel Margin="14,8">
        <TextBlock Name="Track" FontSize="15" FontWeight="Bold" TextTrimming="CharacterEllipsis" Foreground="White"/>
        <TextBlock Name="Artist" FontSize="12" Margin="0,2,0,0" Foreground="#FFF8E1"/>
        <ProgressBar Name="Progress" Height="5" Margin="0,7,0,4" Minimum="0" Maximum="1" Foreground="#FFE48A" Background="#A4FFFFFF"/>
        <StackPanel Orientation="Horizontal" HorizontalAlignment="Center">
          <Button Name="Previous" Content="◀◀" FontSize="11" Width="46" Height="30" Margin="3" Background="Transparent" BorderBrush="Transparent" Foreground="White" ToolTip="上一首"/>
          <Button Name="PlayPause" Content="▶" Width="54" Height="30" Margin="3" ToolTip="播放或暂停"/>
          <Button Name="Next" Content="▶▶" FontSize="11" Width="46" Height="30" Margin="3" Background="Transparent" BorderBrush="Transparent" Foreground="White" ToolTip="下一首"/>
        </StackPanel>
      </StackPanel>
    </Border>
    <Thumb Name="ResizeHandle" Grid.Row="1" Width="20" Height="20" HorizontalAlignment="Right" VerticalAlignment="Bottom" Margin="0,0,5,0" Cursor="SizeNWSE" ToolTip="拖动调整大小">
      <Thumb.Template><ControlTemplate TargetType="Thumb"><Border Background="#FFF5D7" CornerRadius="4"><TextBlock Text="◢" Foreground="#8B5853" HorizontalAlignment="Center" VerticalAlignment="Center"/></Border></ControlTemplate></Thumb.Template>
    </Thumb>
  </Grid>
</Window>
'@
$window = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
$layoutPath = Join-Path $PSScriptRoot '唱片组件布局.json'
if ($env:TOMATO_TEST_PERSIST -eq '1') { $layoutPath = Join-Path $env:TEMP 'tomato-layout-selftest.json' }
if (-not $PreviewPath -and -not $TestControls -and (Test-Path -LiteralPath $layoutPath)) {
    try {
        $layout = Get-Content -LiteralPath $layoutPath -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($layout.width -ge 240 -and $layout.height -ge 290 -and $layout.width -le 1200 -and $layout.height -le 1200 -and $layout.left -ge -100 -and $layout.top -ge -100 -and $layout.left -lt [System.Windows.SystemParameters]::VirtualScreenWidth -and $layout.top -lt [System.Windows.SystemParameters]::VirtualScreenHeight) {
            $window.Left = $layout.left; $window.Top = $layout.top; $window.Width = $layout.width; $window.Height = $layout.height
        }
    } catch { }
}
$saveLayoutTimer = New-Object System.Windows.Threading.DispatcherTimer
$saveLayoutTimer.Interval = [TimeSpan]::FromMilliseconds(800)
$saveLayoutTimer.Add_Tick({
    $saveLayoutTimer.Stop()
    try { @{ left=$window.Left; top=$window.Top; width=$window.Width; height=$window.Height } | ConvertTo-Json | Set-Content -LiteralPath $layoutPath -Encoding UTF8 } catch { }
})
$queueSave = { if ($window.IsLoaded) { $saveLayoutTimer.Stop(); $saveLayoutTimer.Start() } }
$window.Add_LocationChanged($queueSave)
$window.Add_SizeChanged($queueSave)
$resizeHandle = $window.FindName('ResizeHandle')
$resizeHandle.Add_DragDelta({ param($sender, $e)
    $window.Width = [Math]::Max($window.MinWidth, [Math]::Min(1200, $window.Width + $e.HorizontalChange))
    $window.Height = [Math]::Max($window.MinHeight, [Math]::Min(1200, $window.Height + $e.VerticalChange))
})
$artwork = $window.FindName('Artwork')
$bitmap = New-Object System.Windows.Media.Imaging.BitmapImage
$bitmap.BeginInit()
$bitmap.UriSource = [Uri](Join-Path $PSScriptRoot '唱片组件透明素材.png')
$bitmap.CacheOption = [System.Windows.Media.Imaging.BitmapCacheOption]::OnLoad
$bitmap.EndInit()
$artwork.Source = $bitmap
$track = $window.FindName('Track'); $artist = $window.FindName('Artist'); $progress = $window.FindName('Progress')
$play = $window.FindName('PlayPause'); $prev = $window.FindName('Previous'); $next = $window.FindName('Next')
$script:currentSession = $null
function Update-Media {
    try {
        $session = @($manager.GetSessions() | Where-Object { $_.SourceAppUserModelId -match 'cloudmusic|netease' }) | Select-Object -First 1
        $script:currentSession = $session
        if (-not $session) {
            $track.Text='打开网易云音乐播放歌曲'; $artist.Text='等待网易云播放'; $progress.Value=0
            $play.IsEnabled=$false; $prev.IsEnabled=$false; $next.IsEnabled=$false
            return
        }
        $info = $session.GetPlaybackInfo()
        $properties = Get-AsyncResult ($session.TryGetMediaPropertiesAsync()) ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionMediaProperties])
        $track.Text = if ($properties.Title) { $properties.Title } else { '网易云音乐' }
        $artist.Text = if ($properties.Artist) { $properties.Artist } else { '正在播放' }
        $play.Content = if ($info.PlaybackStatus.ToString() -eq 'Playing') { '❚❚' } else { '▶' }
        $play.IsEnabled=$info.Controls.IsPlayPauseToggleEnabled; $prev.IsEnabled=$info.Controls.IsPreviousEnabled; $next.IsEnabled=$info.Controls.IsNextEnabled
        $timeline=$session.GetTimelineProperties()
        if ($timeline.EndTime.TotalSeconds -gt 0) { $progress.Value=[Math]::Min(1,[Math]::Max(0,$timeline.Position.TotalSeconds / $timeline.EndTime.TotalSeconds)) } else { $progress.Value=0 }
    } catch { $artist.Text='等待播放器连接' }
}
$play.Add_Click({ if ($script:currentSession) { $null=Get-AsyncResult ($script:currentSession.TryTogglePlayPauseAsync()) ([bool]); Update-Media } })
$prev.Add_Click({ if ($script:currentSession) { $null=Get-AsyncResult ($script:currentSession.TrySkipPreviousAsync()) ([bool]); Update-Media } })
$next.Add_Click({ if ($script:currentSession) { $null=Get-AsyncResult ($script:currentSession.TrySkipNextAsync()) ([bool]); Update-Media } })
$context = New-Object System.Windows.Controls.ContextMenu
$close = New-Object System.Windows.Controls.MenuItem
$close.Header = '关闭唱片组件'
$close.Add_Click({ $window.Close() })
[void]$context.Items.Add($close)
$window.ContextMenu = $context
$window.Add_MouseLeftButtonDown({ if ($_.OriginalSource -isnot [System.Windows.Controls.Button] -and -not $resizeHandle.IsMouseOver) { $window.DragMove() } })
$timer=New-Object System.Windows.Threading.DispatcherTimer
$timer.Interval=[TimeSpan]::FromSeconds(2)
$timer.Add_Tick({
    Update-Media
    $foreground = [TomatoWindow]::GetForegroundWindow()
    $className = New-Object System.Text.StringBuilder 256
    [void][TomatoWindow]::GetClassName($foreground, $className, $className.Capacity)
    $desktopFocused = $className.ToString() -in @('Progman','WorkerW','SHELLDLL_DefView')
    if ($desktopFocused -and $window.WindowState -eq [System.Windows.WindowState]::Minimized) { $window.WindowState = [System.Windows.WindowState]::Normal }
    $handle = (New-Object System.Windows.Interop.WindowInteropHelper $window).Handle
    [TomatoWindow]::AnchorAboveDesktop($handle)
})
$window.Add_Closed({ $timer.Stop(); $saveLayoutTimer.Stop() })
Update-Media
if ($env:TOMATO_TEST_PERSIST -eq '1') {
    $window.Opacity = 0; $window.Show()
    $window.Left = 100; $window.Top = 120
    $resizeHandle.RaiseEvent((New-Object System.Windows.Controls.Primitives.DragDeltaEventArgs 20, 30))
    $frame = New-Object System.Windows.Threading.DispatcherFrame
    $endTest = New-Object System.Windows.Threading.DispatcherTimer
    $endTest.Interval = [TimeSpan]::FromSeconds(2)
    $endTest.Add_Tick({ $endTest.Stop(); $frame.Continue = $false })
    $endTest.Start()
    [System.Windows.Threading.Dispatcher]::PushFrame($frame)
    $saved = Get-Content -LiteralPath $layoutPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($saved.left -ne 100 -or $saved.top -ne 120 -or $saved.width -ne 380 -or $saved.height -ne 580) { throw 'Layout persistence test failed.' }
    $window.Close()
    Remove-Item -LiteralPath $layoutPath
    Write-Output 'Position and resized dimensions saved successfully.'
    return
}
if ($env:TOMATO_TEST_LAYOUT -eq '1') {
    $oldWidth = $window.Width; $oldHeight = $window.Height
    $resizeHandle.RaiseEvent((New-Object System.Windows.Controls.Primitives.DragDeltaEventArgs 40, 60))
    if ($window.Width -ne ($oldWidth + 40) -or $window.Height -ne ($oldHeight + 60)) { throw 'Resize handle test failed.' }
    Write-Output "Resize handle test passed: $oldWidth x $oldHeight -> $($window.Width) x $($window.Height)."
    return
}
if ($TestControls) {
    if (-not $script:currentSession -or -not $play.IsEnabled) { throw 'NetEase media control is unavailable.' }
    $before = $script:currentSession.GetPlaybackInfo().PlaybackStatus.ToString()
    if ($before -ne 'Playing') { throw "Expected playing state, got $before" }
    try {
        $play.RaiseEvent((New-Object System.Windows.RoutedEventArgs ([System.Windows.Controls.Button]::ClickEvent)))
        Start-Sleep -Milliseconds 250
        $paused = $script:currentSession.GetPlaybackInfo().PlaybackStatus.ToString()
        if ($paused -ne 'Paused') { throw "Pause button failed: $paused" }
    } finally {
        if ($script:currentSession.GetPlaybackInfo().PlaybackStatus.ToString() -eq 'Paused') {
            $play.RaiseEvent((New-Object System.Windows.RoutedEventArgs ([System.Windows.Controls.Button]::ClickEvent)))
        }
    }
    Start-Sleep -Milliseconds 250
    $after = $script:currentSession.GetPlaybackInfo().PlaybackStatus.ToString()
    if ($after -ne 'Playing') { throw "Playback was not restored: $after" }
    Write-Output "Button test passed: $before -> $paused -> $after"
    return
}
if ($PreviewPath) {
    $content = $window.Content
    $content.Measure((New-Object System.Windows.Size 360, 550))
    $content.Arrange((New-Object System.Windows.Rect 0, 0, 360, 550))
    $content.UpdateLayout()
    $render = New-Object System.Windows.Media.Imaging.RenderTargetBitmap 360, 550, 96, 96, ([System.Windows.Media.PixelFormats]::Pbgra32)
    $render.Render($content)
    $encoder = New-Object System.Windows.Media.Imaging.PngBitmapEncoder
    $encoder.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($render))
    $stream = [System.IO.File]::Create($PreviewPath)
    try { $encoder.Save($stream) } finally { $stream.Dispose() }
    return
}
$window.Add_Loaded({
    $handle = (New-Object System.Windows.Interop.WindowInteropHelper $window).Handle
    [void][TomatoWindow]::ShowWindow($handle, 4)
})
$timer.Start()
[void]$window.ShowDialog()
