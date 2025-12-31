using System.Windows;

namespace Doclayer.ShellExtension;

/// <summary>
/// Gatekeeper Dialog - Confirmation before browser OAuth launch.
/// 
/// Per UX research, users felt "startled" when the browser opened unexpectedly.
/// This dialog provides a confirmation step before launching browser OAuth.
/// </summary>
public partial class GatekeeperDialog : Window
{
    public GatekeeperDialog()
    {
        InitializeComponent();
    }

    private void Connect_Click(object sender, RoutedEventArgs e)
    {
        DialogResult = true;
        Close();
    }

    private void Cancel_Click(object sender, RoutedEventArgs e)
    {
        DialogResult = false;
        Close();
    }
}
