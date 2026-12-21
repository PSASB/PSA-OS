using System;
using System.IO;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Input;
using System.Windows.Threading;
using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Xml.Serialization;
public class Preferences {
 public string[] Apps=new string[]{"",""};
 public string[] Art=new string[]{"",""};
 public bool Verse=true, Full=false;
 public int First=0;
}
public class Selector : Window {
 static string dir=Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),"PSA-OS"), file=Path.Combine(dir,"settings.xml");
 static XmlSerializer xml=new XmlSerializer(typeof(Preferences));
 static string[] modes={"Workstation","Gaming"};
 Preferences p=new Preferences(); int active; bool editing=false;
 Canvas board=new Canvas{Width=1366,Height=768,Background=Brush("#0D1016")};
 Border[] cards=new Border[2]; TextBlock status,clock,verse;
 DispatcherTimer timer=new DispatcherTimer();
 static SolidColorBrush Brush(string c){return new SolidColorBrush((Color)ColorConverter.ConvertFromString(c));}
 T Put<T>(T item,int x,int y) where T:UIElement {Canvas.SetLeft(item,x); Canvas.SetTop(item,y);board.Children.Add(item);return item;}
 TextBlock Label(string s,int x,int y,int size){return Put(new TextBlock{Text=s,FontSize=size,Foreground=Brush("#F5F4EF")},x,y);}
 Button ActionButton(string text,int x,int y,Action fn){var a=Put(new Button{Content=text,Padding=new Thickness(16,7,16,7),Background=Brush("#252B36"),Foreground=Brushes.White,BorderThickness=new Thickness(0),FontSize=16},x,y);a.Click+=delegate{fn();};return a;}
 public Selector(bool test){
  Title="PSA OS";Width=1100;Height=655;WindowStartupLocation=WindowStartupLocation.CenterScreen;Background=board.Background;
  Content=new Viewbox{Child=board};
  Label("PSA OS",48,32,27).FontWeight=FontWeights.Bold;clock=Label("",948,38,19);
  ActionButton("Customize",1060,30,Edit);ActionButton("Exit",1230,30,Close);
  status=Label("",207,714,16);status.Width=960;status.TextTrimming=TextTrimming.CharacterEllipsis;
  if(!test && File.Exists(file))try{using(var r=File.OpenRead(file)){var q=(Preferences)xml.Deserialize(r);if(q.Apps.Length!=2||q.Art.Length!=2||q.First<0||q.First>1)throw new Exception();p=q;}}catch{status.Text="Settings unreadable. Using defaults for this session.";}
  for(int i=0;i<2;i++){
   int n=i;var g=new Grid();var shade=new Border{CornerRadius=new CornerRadius(20),Background=new LinearGradientBrush(Colors.Transparent,Color.FromArgb(210,0,0,0),90){StartPoint=new Point(0,0.56),EndPoint=new Point(0,1)}};g.Children.Add(shade);
   var title=new TextBlock{Text=modes[i],FontSize=36,Foreground=Brushes.White,FontWeight=FontWeights.SemiBold,VerticalAlignment=VerticalAlignment.Bottom,Margin=new Thickness(30,0,0,32)};g.Children.Add(title);
   cards[i]=Put(new Border{Width=464,Height=538,CornerRadius=new CornerRadius(24),BorderThickness=new Thickness(4),Child=g,Cursor=Cursors.Hand},207+488*i,119);
   cards[i].MouseEnter+=delegate{FocusMode(n);};cards[i].MouseLeftButtonUp+=delegate{FocusMode(n);Launch();};
  }
  verse=Label("பாதம் முதல் வானம் வரை எந்தன் களம்\nபார்வை படும் தூரம் ஆளப் போகும் நிலம்\nசேனை தேவையில்லை நானே எந்தன் பலம்",229,166,16);verse.FontFamily=new FontFamily("Nirmala UI");verse.Width=420;verse.TextAlignment=TextAlignment.Center;verse.IsHitTestVisible=false;verse.Effect=new System.Windows.Media.Effects.DropShadowEffect{BlurRadius=6,ShadowDepth=1};
  Label("A / D   Select       Enter   Open       Ctrl+Alt+Home   Return       C   Customize       F11   Full screen       Esc   Windows",207,677,17);
  Refresh();FocusMode(p.First);if(p.Full)Fullscreen();
  PreviewKeyDown+=delegate(object o,KeyEventArgs e){if(editing||e.IsRepeat)return;switch(e.Key){case Key.A:case Key.Left:FocusMode(0);break;case Key.D:case Key.Right:FocusMode(1);break;case Key.Tab:FocusMode(1-active);break;case Key.Space:case Key.Enter:Launch();break;case Key.C:Edit();break;case Key.F11:Fullscreen();break;case Key.Escape:case Key.Back:Close();break;default:return;}e.Handled=true;};
  timer.Interval=TimeSpan.FromMilliseconds(80);timer.Tick+=delegate{CheckShell();clock.Text=DateTime.Now.ToString("HH:mm");if(IsActive&&!editing)Controller();};if(!test){Session();timer.Start();}Closed+=delegate{timer.Stop();};
 }
 void Fullscreen(){bool full=WindowStyle==WindowStyle.None;WindowState=WindowState.Normal;WindowStyle=full?WindowStyle.SingleBorderWindow:WindowStyle.None;if(!full)WindowState=WindowState.Maximized;}
 void FocusMode(int i){active=i;for(int j=0;j<2;j++)cards[j].BorderBrush=i==j?Brush("#F4DBAA"):Brushes.Transparent;}
 void Refresh(){for(int i=0;i<2;i++){
  cards[i].Background=new LinearGradientBrush(i==0?Color.FromRgb(61,120,161):Color.FromRgb(67,104,91),Color.FromRgb(20,30,38),90);
  if(!String.IsNullOrEmpty(p.Art[i]))try{var image=new BitmapImage();image.BeginInit();image.CacheOption=BitmapCacheOption.OnLoad;image.DecodePixelWidth=1000;image.UriSource=new Uri(p.Art[i],UriKind.Absolute);image.EndInit();cards[i].Background=new ImageBrush(image){Stretch=Stretch.UniformToFill};}catch{status.Text="Image unavailable. Choose a local JPG or PNG in Customize.";}
 }verse.Visibility=p.Verse?Visibility.Visible:Visibility.Hidden;}
 [DllImport("user32.dll")] static extern bool RegisterHotKey(IntPtr h,int id,uint mods,uint key);
 [DllImport("user32.dll")] static extern bool UnregisterHotKey(IntPtr h,int id);
 [DllImport("user32.dll")] static extern bool SetForegroundWindow(IntPtr h);
 [DllImport("user32.dll")] static extern bool ShowWindowAsync(IntPtr h,int cmd);
 IntPtr hwnd;int running=-1,ticks;bool waiting,hot;
 Process FindApp(int n){string f=p.Apps[n];if(String.IsNullOrEmpty(f)||!f.EndsWith(".exe",StringComparison.OrdinalIgnoreCase))return null;
 foreach(var proc in Process.GetProcessesByName(Path.GetFileNameWithoutExtension(f)))try{if(proc.SessionId==Process.GetCurrentProcess().SessionId && String.Equals(proc.MainModule.FileName,f,StringComparison.OrdinalIgnoreCase))return proc;}catch{}return null;}
 void ReturnHome(string reason){running=-1;waiting=false;Show();WindowState=p.Full?WindowState.Maximized:WindowState.Normal;Activate();SetForegroundWindow(hwnd);status.Text=reason;}
 void CheckShell(){if(running<0||++ticks%10!=0)return;var proc=FindApp(running);
 if(proc==null && (waiting||ticks>=60))ReturnHome("Back in PSA OS");
 else if(waiting&&ticks>200)ReturnHome("Workstation still active. Exit WacOS before entering Gaming.");}
 void SwitchBack(){if(editing||waiting)return;
 if(running==0 && String.Equals(Path.GetFileName(p.Apps[0]),"WacOSShell.exe",StringComparison.OrdinalIgnoreCase)&&FindApp(0)!=null){
  try{Process.Start(new ProcessStartInfo(p.Apps[0],"--sair"){WorkingDirectory=Path.GetDirectoryName(p.Apps[0])});waiting=true;ticks=0;return;}catch{ReturnHome("Use WacOS Quit to restore Explorer.");return;}}
 if(running==1){var game=FindApp(1);if(game!=null && game.MainWindowHandle!=IntPtr.Zero)ShowWindowAsync(game.MainWindowHandle,6);}
 ReturnHome("Applications remain open. Save your work before switching.");}
 void Session(){SourceInitialized+=delegate{hwnd=new System.Windows.Interop.WindowInteropHelper(this).Handle;var src=System.Windows.Interop.HwndSource.FromHwnd(hwnd);src.AddHook(Message);hot=RegisterHotKey(hwnd,102,0x4003,0x24);if(!hot)status.Text="Ctrl+Alt+Home unavailable. Use Alt+Tab to return.";};Closed+=delegate{if(hot)UnregisterHotKey(hwnd,102);};}
 IntPtr Message(IntPtr h,int m,IntPtr w,IntPtr l,ref bool handled){if(m==0x312&&w.ToInt32()==102){handled=true;Dispatcher.BeginInvoke(new Action(SwitchBack));}return IntPtr.Zero;}
 void Launch(){try{string app=p.Apps[active];if(String.IsNullOrEmpty(app)||!File.Exists(app)){status.Text="Choose the installed "+(active==0?"WacOS":"WPS5")+" launcher in Customize. Windows stays available.";return;}
 if(!Array.Exists(new[]{".exe",".lnk"},x=>String.Equals(Path.GetExtension(app),x,StringComparison.OrdinalIgnoreCase)))throw new Exception("Select an executable or shortcut.");
 if(waiting)return;
 if(active==1 && FindApp(0)!=null){status.Text="Exit Workstation with Ctrl+Alt+Home before entering Gaming.";running=0;return;}
 var existing=FindApp(active);
 if(existing!=null&&existing.MainWindowHandle!=IntPtr.Zero){ShowWindowAsync(existing.MainWindowHandle,9);SetForegroundWindow(existing.MainWindowHandle);}
 else if(existing==null)Process.Start(new ProcessStartInfo(app){UseShellExecute=true,WorkingDirectory=Path.GetDirectoryName(app)});
 else {status.Text="Already running. Use its tray icon or Alt+Tab.";return;}
 running=active;ticks=0;WindowState=WindowState.Minimized;
 }catch(Exception ex){status.Text=ex.Message;}}
 void Edit(){editing=true;try{
 var panel=new StackPanel{Margin=new Thickness(24)};var w=new Window{Owner=this,Title="Customize PSA OS",Width=650,SizeToContent=SizeToContent.Height,WindowStartupLocation=WindowStartupLocation.CenterOwner,Content=panel,Background=Brush("#181D26")};
 var fields=new TextBox[4];for(int i=0;i<4;i++){int n=i;panel.Children.Add(new TextBlock{Text=modes[i%2]+(i<2?" launcher":" picture"),Foreground=Brushes.White,Margin=new Thickness(0,8,0,4)});var row=new DockPanel();panel.Children.Add(row);var b=new Button{Content=" Browse ",Padding=new Thickness(6)};DockPanel.SetDock(b,Dock.Right);row.Children.Add(b);fields[i]=new TextBox{Text=i<2?p.Apps[i]:p.Art[i-2],Padding=new Thickness(6)};row.Children.Add(fields[i]);b.Click+=delegate{var d=new Microsoft.Win32.OpenFileDialog{Filter=n<2?"Application or shortcut|*.exe;*.lnk":"Picture|*.jpg;*.jpeg;*.png",DereferenceLinks=false};if(d.ShowDialog(w)==true)fields[n].Text=d.FileName;};}
 var first=new ComboBox{ItemsSource=modes,SelectedIndex=p.First,Margin=new Thickness(0,4,0,10)};panel.Children.Add(new TextBlock{Text="Default selection",Foreground=Brushes.White,Margin=new Thickness(0,12,0,0)});panel.Children.Add(first);
 var v=new CheckBox{Content="Show Tamil verse",Foreground=Brushes.White,IsChecked=p.Verse};var f=new CheckBox{Content="Start full screen next time",Foreground=Brushes.White,IsChecked=p.Full,Margin=new Thickness(0,8,0,12)};panel.Children.Add(v);panel.Children.Add(f);
 var save=new Button{Content="Save preferences",Padding=new Thickness(8)};panel.Children.Add(save);save.Click+=delegate{try{var q=new Preferences{Verse=v.IsChecked==true,Full=f.IsChecked==true,First=first.SelectedIndex};for(int i=0;i<4;i++){var s=fields[i].Text.Trim();if(s!=""&&(!Path.IsPathRooted(s)||s.StartsWith(@"\\")||!File.Exists(s)))throw new Exception("Select a local file or clear the field.");if(i<2)q.Apps[i]=s;else q.Art[i-2]=s;}
 Directory.CreateDirectory(dir);string tmp=Path.Combine(dir,Guid.NewGuid()+".tmp");using(var stream=File.Create(tmp))xml.Serialize(stream,q);if(File.Exists(file))File.Replace(tmp,file,file+".bak");else File.Move(tmp,file);p=q;status.Text="Saved for this Windows account.";Refresh();FocusMode(p.First);w.Close();}catch(Exception ex){MessageBox.Show(w,ex.Message);}};w.ShowDialog();
 }finally{editing=false;}}
 [StructLayout(LayoutKind.Sequential)]struct Pad{public uint id;public ushort buttons;public byte lt,rt;public short x,y,rx,ry;}
 [DllImport("xinput1_4.dll")]static extern uint XInputGetState(uint id,out Pad pad);
 int prev;bool disabled;
 void Controller(){if(disabled)return;try{Pad s;if(XInputGetState(0,out s)!=0){prev=0;return;}int keys=s.buttons;if(s.x < -16000)keys|=4;if(s.x>16000)keys|=8;int hit=keys & ~prev;prev=keys;if((hit&4)!=0)FocusMode(0);if((hit&8)!=0)FocusMode(1);if((hit&4096)!=0)Launch();if((hit&8192)!=0)Close();}catch{disabled=true;}}
 [STAThread]public static int Main(string[] args){try{bool test=args.Length>0&&args[0]=="--test";if(!test && Process.GetProcessesByName(Process.GetCurrentProcess().ProcessName).Length>1)return 0;var app=new Application();var s=new Selector(test);if(!test)return app.Run(s);
 s.FocusMode(1);if(s.active!=1)return 2;s.FocusMode(0);s.Launch();if(!s.status.Text.Contains("WacOS"))return 3;s.status.Text="";s.clock.Text="12:00";
 var size=new Size(1366,768);s.board.Measure(size);s.board.Arrange(new Rect(size));s.board.UpdateLayout();var bitmap=new RenderTargetBitmap(1366,768,96,96,PixelFormats.Pbgra32);bitmap.Render(s.board);var png=new PngBitmapEncoder();png.Frames.Add(BitmapFrame.Create(bitmap));using(var stream=File.Create("Selector.png"))png.Save(stream);return 0;
 }catch(Exception ex){if(args.Length>0)File.WriteAllText("selector-error.txt",ex.ToString());else MessageBox.Show(ex.Message);return 1;}}
}
