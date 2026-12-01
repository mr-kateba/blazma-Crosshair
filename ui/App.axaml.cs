using Avalonia;
using Avalonia.Controls.ApplicationLifetimes;
using Avalonia.Markup.Xaml;
using Nakhla.Services;
using Nakhla.ViewModels;
using Nakhla.Views;

namespace Nakhla;

public partial class App : Application
{
    public override void Initialize() => AvaloniaXamlLoader.Load(this);

    public override void OnFrameworkInitializationCompleted()
    {
        if (ApplicationLifetime is IClassicDesktopStyleApplicationLifetime desktop)
        {
            OverlayService.CloseLegacyOverlay();

            var viewModel = new MainViewModel(new ConfigService(), new OverlayService());

            desktop.MainWindow = new MainWindow { DataContext = viewModel };
            desktop.ShutdownRequested += (_, _) => viewModel.Flush();
        }

        base.OnFrameworkInitializationCompleted();
    }
}
