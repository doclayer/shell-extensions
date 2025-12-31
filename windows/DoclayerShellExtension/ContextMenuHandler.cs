using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Runtime.InteropServices;
using System.Text;

namespace Doclayer.ShellExtension;

/// <summary>
/// Windows Shell Context Menu Handler for Doclayer.
/// 
/// Implements IContextMenu to provide right-click menu integration in Windows Explorer.
/// Shows different menu items based on authentication state.
/// </summary>
[ComVisible(true)]
[Guid("8A7C5E3D-9B4F-4A2E-B1C6-D5E8F9A0B3C2")]
[ClassInterface(ClassInterfaceType.None)]
public class ContextMenuHandler : IShellExtInit, IContextMenu
{
    private readonly List<string> _selectedFiles = new();
    private readonly DoclayerLocalClient _client = new();

    // Supported document extensions
    private static readonly HashSet<string> SupportedExtensions = new(StringComparer.OrdinalIgnoreCase)
    {
        ".pdf", ".docx", ".doc", ".xlsx", ".xls", ".pptx", ".ppt",
        ".txt", ".rtf", ".odt", ".ods", ".odp", ".csv", ".md"
    };

    #region IShellExtInit

    public int Initialize(IntPtr pidlFolder, IntPtr pDataObj, IntPtr hKeyProgID)
    {
        if (pDataObj == IntPtr.Zero)
            return HResults.E_INVALIDARG;

        try
        {
            // Get selected files from data object
            _selectedFiles.Clear();
            var files = GetSelectedFiles(pDataObj);
            
            foreach (var file in files)
            {
                var ext = Path.GetExtension(file);
                if (SupportedExtensions.Contains(ext) || Directory.Exists(file))
                {
                    _selectedFiles.Add(file);
                }
            }

            return _selectedFiles.Count > 0 ? HResults.S_OK : HResults.E_FAIL;
        }
        catch
        {
            return HResults.E_FAIL;
        }
    }

    private static List<string> GetSelectedFiles(IntPtr pDataObj)
    {
        var files = new List<string>();
        
        // Use CF_HDROP format to get file paths
        // This is a simplified implementation - production code should use proper COM interop
        try
        {
            // In a real implementation, you would:
            // 1. Query IDataObject for CF_HDROP format
            // 2. Use DragQueryFile to enumerate files
            // For now, return empty - the actual implementation requires more COM interop
        }
        catch
        {
            // Ignore errors
        }

        return files;
    }

    #endregion

    #region IContextMenu

    public int QueryContextMenu(IntPtr hMenu, uint indexMenu, uint idCmdFirst, uint idCmdLast, uint uFlags)
    {
        if ((uFlags & 0x000F) == CMF.CMF_DEFAULTONLY)
            return MakeHResult(0, 0, 0);

        try
        {
            bool isAuthenticated = _client.IsAuthenticated();
            string? userEmail = _client.GetUserEmail();

            // Create submenu for Doclayer
            IntPtr hSubMenu = NativeMethods.CreatePopupMenu();
            uint cmdId = idCmdFirst;

            if (isAuthenticated)
            {
                // Authenticated menu
                InsertMenuItem(hSubMenu, 0, cmdId++, "Analyze", true);
                InsertMenuItem(hSubMenu, 1, cmdId++, "Ask...", true);
                InsertMenuItem(hSubMenu, 2, cmdId++, "Export", true);
                InsertMenuSeparator(hSubMenu, 3);
                InsertMenuItem(hSubMenu, 4, cmdId++, "Settings", true);
                InsertMenuItem(hSubMenu, 5, cmdId++, $"Log Out ({userEmail ?? "user"})", true);
            }
            else
            {
                // Not authenticated menu
                InsertMenuItem(hSubMenu, 0, cmdId++, "Log in to Doclayer...", true);
            }

            // Add main Doclayer menu item with submenu
            var mii = new MENUITEMINFO
            {
                cbSize = (uint)Marshal.SizeOf<MENUITEMINFO>(),
                fMask = MIIM.MIIM_STRING | MIIM.MIIM_SUBMENU | MIIM.MIIM_ID,
                wID = cmdId,
                hSubMenu = hSubMenu,
                dwTypeData = "Doclayer"
            };

            NativeMethods.InsertMenuItem(hMenu, indexMenu, true, ref mii);

            return MakeHResult(0, 0, cmdId - idCmdFirst + 1);
        }
        catch
        {
            return MakeHResult(0, 0, 0);
        }
    }

    public int InvokeCommand(IntPtr pici)
    {
        try
        {
            // Get command info
            var ici = Marshal.PtrToStructure<CMINVOKECOMMANDINFO>(pici);
            int cmdId = GetCommandId(ici.lpVerb);

            bool isAuthenticated = _client.IsAuthenticated();

            if (!isAuthenticated)
            {
                // Only "Log in" is available
                if (cmdId == 0)
                {
                    ShowGatekeeperDialog();
                }
            }
            else
            {
                switch (cmdId)
                {
                    case 0: // Analyze
                        ExecuteAnalyze();
                        break;
                    case 1: // Ask
                        ExecuteAsk();
                        break;
                    case 2: // Export
                        ExecuteExport();
                        break;
                    case 3: // Settings
                        ExecuteSettings();
                        break;
                    case 4: // Log Out
                        ExecuteLogOut();
                        break;
                }
            }

            return HResults.S_OK;
        }
        catch
        {
            return HResults.E_FAIL;
        }
    }

    public int GetCommandString(IntPtr idCmd, uint uType, IntPtr pReserved, StringBuilder pszName, uint cchMax)
    {
        return HResults.E_NOTIMPL;
    }

    #endregion

    #region Menu Actions

    private void ShowGatekeeperDialog()
    {
        // Show Gatekeeper dialog before browser launch
        var dialog = new GatekeeperDialog();
        if (dialog.ShowDialog() == true)
        {
            // User confirmed - launch browser for OAuth
            LaunchBrowserAuth();
        }
    }

    private void LaunchBrowserAuth()
    {
        try
        {
            var authUrl = "https://app.doclayer.ai/auth/login?source=shell-extension";
            Process.Start(new ProcessStartInfo
            {
                FileName = authUrl,
                UseShellExecute = true
            });
        }
        catch
        {
            // Ignore errors
        }
    }

    private void ExecuteAnalyze()
    {
        foreach (var file in _selectedFiles)
        {
            // Set status to processing
            _client.SetFileStatus(file, ProcessingStatus.Processing);

            // Execute CLI command
            ExecuteCli($"files analyze \"{file}\"");
        }
    }

    private void ExecuteAsk()
    {
        // For Ask, we need to prompt for a question
        // This would open a small input dialog
        // For now, just open the web UI
        try
        {
            Process.Start(new ProcessStartInfo
            {
                FileName = "https://app.doclayer.ai/ask",
                UseShellExecute = true
            });
        }
        catch
        {
            // Ignore errors
        }
    }

    private void ExecuteExport()
    {
        foreach (var file in _selectedFiles)
        {
            ExecuteCli($"files analyze \"{file}\" --format xlsx");
        }
    }

    private void ExecuteSettings()
    {
        try
        {
            Process.Start(new ProcessStartInfo
            {
                FileName = "https://app.doclayer.ai/settings",
                UseShellExecute = true
            });
        }
        catch
        {
            // Ignore errors
        }
    }

    private void ExecuteLogOut()
    {
        _client.ClearAuthState();
        // Force Explorer to refresh context menu state
    }

    private void ExecuteCli(string arguments)
    {
        try
        {
            var startInfo = new ProcessStartInfo
            {
                FileName = "doclayer",
                Arguments = arguments,
                UseShellExecute = false,
                CreateNoWindow = true,
                RedirectStandardOutput = true,
                RedirectStandardError = true
            };

            Process.Start(startInfo);
        }
        catch
        {
            // If doclayer CLI is not in PATH, try full path
            try
            {
                var appData = Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData);
                var cliPath = Path.Combine(appData, "Doclayer", "bin", "doclayer.exe");
                
                if (File.Exists(cliPath))
                {
                    var startInfo = new ProcessStartInfo
                    {
                        FileName = cliPath,
                        Arguments = arguments,
                        UseShellExecute = false,
                        CreateNoWindow = true
                    };
                    Process.Start(startInfo);
                }
            }
            catch
            {
                // Ignore errors
            }
        }
    }

    #endregion

    #region Helpers

    private static void InsertMenuItem(IntPtr hMenu, uint position, uint id, string text, bool enabled)
    {
        var mii = new MENUITEMINFO
        {
            cbSize = (uint)Marshal.SizeOf<MENUITEMINFO>(),
            fMask = MIIM.MIIM_STRING | MIIM.MIIM_ID | MIIM.MIIM_STATE,
            wID = id,
            fState = enabled ? MFS.MFS_ENABLED : MFS.MFS_DISABLED,
            dwTypeData = text
        };
        NativeMethods.InsertMenuItem(hMenu, position, true, ref mii);
    }

    private static void InsertMenuSeparator(IntPtr hMenu, uint position)
    {
        var mii = new MENUITEMINFO
        {
            cbSize = (uint)Marshal.SizeOf<MENUITEMINFO>(),
            fMask = MIIM.MIIM_TYPE,
            fType = MFT.MFT_SEPARATOR
        };
        NativeMethods.InsertMenuItem(hMenu, position, true, ref mii);
    }

    private static int GetCommandId(IntPtr lpVerb)
    {
        // Check if it's a numeric command ID
        if ((long)lpVerb < 0xFFFF)
        {
            return (int)lpVerb;
        }
        return -1;
    }

    private static int MakeHResult(int sev, int fac, int code)
    {
        return (sev << 31) | (fac << 16) | code;
    }

    #endregion
}

#region COM Interfaces and Structures

[ComImport]
[InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
[Guid("000214E8-0000-0000-C000-000000000046")]
public interface IShellExtInit
{
    int Initialize(IntPtr pidlFolder, IntPtr pDataObj, IntPtr hKeyProgID);
}

[ComImport]
[InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
[Guid("000214E4-0000-0000-C000-000000000046")]
public interface IContextMenu
{
    int QueryContextMenu(IntPtr hMenu, uint indexMenu, uint idCmdFirst, uint idCmdLast, uint uFlags);
    int InvokeCommand(IntPtr pici);
    int GetCommandString(IntPtr idCmd, uint uType, IntPtr pReserved, StringBuilder pszName, uint cchMax);
}

[StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
public struct MENUITEMINFO
{
    public uint cbSize;
    public uint fMask;
    public uint fType;
    public uint fState;
    public uint wID;
    public IntPtr hSubMenu;
    public IntPtr hbmpChecked;
    public IntPtr hbmpUnchecked;
    public IntPtr dwItemData;
    [MarshalAs(UnmanagedType.LPWStr)]
    public string dwTypeData;
    public uint cch;
    public IntPtr hbmpItem;
}

[StructLayout(LayoutKind.Sequential)]
public struct CMINVOKECOMMANDINFO
{
    public int cbSize;
    public int fMask;
    public IntPtr hwnd;
    public IntPtr lpVerb;
    public IntPtr lpParameters;
    public IntPtr lpDirectory;
    public int nShow;
    public int dwHotKey;
    public IntPtr hIcon;
}

public static class MIIM
{
    public const uint MIIM_STATE = 0x00000001;
    public const uint MIIM_ID = 0x00000002;
    public const uint MIIM_SUBMENU = 0x00000004;
    public const uint MIIM_TYPE = 0x00000010;
    public const uint MIIM_STRING = 0x00000040;
}

public static class MFT
{
    public const uint MFT_SEPARATOR = 0x00000800;
}

public static class MFS
{
    public const uint MFS_ENABLED = 0x00000000;
    public const uint MFS_DISABLED = 0x00000003;
}

public static class CMF
{
    public const uint CMF_DEFAULTONLY = 0x00000001;
}

public static class HResults
{
    public const int S_OK = 0;
    public const int E_FAIL = unchecked((int)0x80004005);
    public const int E_INVALIDARG = unchecked((int)0x80070057);
    public const int E_NOTIMPL = unchecked((int)0x80004001);
}

public static class NativeMethods
{
    [DllImport("user32.dll", SetLastError = true)]
    public static extern IntPtr CreatePopupMenu();

    [DllImport("user32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    public static extern bool InsertMenuItem(IntPtr hMenu, uint item, bool fByPosition, ref MENUITEMINFO lpmi);
}

#endregion
