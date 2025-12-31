using System;
using System.IO;
using System.Runtime.InteropServices;

namespace Doclayer.ShellExtension;

/// <summary>
/// Windows Shell Icon Overlay Handler for Doclayer.
/// 
/// Implements IShellIconOverlayIdentifier to show processing status badges:
/// - Spinning icon for processing
/// - Green checkmark for completed
/// - Yellow warning for failed
/// </summary>
[ComVisible(true)]
[Guid("7B8C4D5E-6A9F-4C3B-A2D1-E8F7C6B5A4D3")]
[ClassInterface(ClassInterfaceType.None)]
public class IconOverlayProcessing : IShellIconOverlayIdentifier
{
    private readonly DoclayerLocalClient _client = new();

    public int IsMemberOf(string path, uint attributes)
    {
        try
        {
            var status = _client.GetFileStatus(path);
            return status == ProcessingStatus.Processing || status == ProcessingStatus.Pending
                ? HResults.S_OK
                : HResults.S_FALSE;
        }
        catch
        {
            return HResults.S_FALSE;
        }
    }

    public int GetOverlayInfo(IntPtr iconFileBuffer, int iconFileBufferSize, out int iconIndex, out uint flags)
    {
        iconIndex = 0;
        flags = ISIOI.ISIOI_ICONFILE | ISIOI.ISIOI_ICONINDEX;

        try
        {
            var iconPath = GetIconPath("badge-processing.ico");
            var chars = iconPath.ToCharArray();
            Marshal.Copy(chars, 0, iconFileBuffer, Math.Min(chars.Length, iconFileBufferSize - 1));
            Marshal.WriteInt16(iconFileBuffer, chars.Length * 2, 0); // Null terminator
            return HResults.S_OK;
        }
        catch
        {
            return HResults.E_FAIL;
        }
    }

    public int GetPriority(out int priority)
    {
        // Lower priority = higher precedence. Use 0 for highest priority.
        priority = 10;
        return HResults.S_OK;
    }

    private static string GetIconPath(string iconName)
    {
        var appData = Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData);
        return Path.Combine(appData, "Doclayer", "icons", iconName);
    }
}

[ComVisible(true)]
[Guid("9C1D2E3F-7B8A-4D5C-B6E7-F8A9C0D1E2F3")]
[ClassInterface(ClassInterfaceType.None)]
public class IconOverlayCompleted : IShellIconOverlayIdentifier
{
    private readonly DoclayerLocalClient _client = new();

    public int IsMemberOf(string path, uint attributes)
    {
        try
        {
            var status = _client.GetFileStatus(path);
            return status == ProcessingStatus.Completed
                ? HResults.S_OK
                : HResults.S_FALSE;
        }
        catch
        {
            return HResults.S_FALSE;
        }
    }

    public int GetOverlayInfo(IntPtr iconFileBuffer, int iconFileBufferSize, out int iconIndex, out uint flags)
    {
        iconIndex = 0;
        flags = ISIOI.ISIOI_ICONFILE | ISIOI.ISIOI_ICONINDEX;

        try
        {
            var iconPath = GetIconPath("badge-completed.ico");
            var chars = iconPath.ToCharArray();
            Marshal.Copy(chars, 0, iconFileBuffer, Math.Min(chars.Length, iconFileBufferSize - 1));
            Marshal.WriteInt16(iconFileBuffer, chars.Length * 2, 0);
            return HResults.S_OK;
        }
        catch
        {
            return HResults.E_FAIL;
        }
    }

    public int GetPriority(out int priority)
    {
        priority = 11;
        return HResults.S_OK;
    }

    private static string GetIconPath(string iconName)
    {
        var appData = Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData);
        return Path.Combine(appData, "Doclayer", "icons", iconName);
    }
}

[ComVisible(true)]
[Guid("A2B3C4D5-8E9F-4A5B-C6D7-E8F9A0B1C2D3")]
[ClassInterface(ClassInterfaceType.None)]
public class IconOverlayFailed : IShellIconOverlayIdentifier
{
    private readonly DoclayerLocalClient _client = new();

    public int IsMemberOf(string path, uint attributes)
    {
        try
        {
            var status = _client.GetFileStatus(path);
            return status == ProcessingStatus.Failed
                ? HResults.S_OK
                : HResults.S_FALSE;
        }
        catch
        {
            return HResults.S_FALSE;
        }
    }

    public int GetOverlayInfo(IntPtr iconFileBuffer, int iconFileBufferSize, out int iconIndex, out uint flags)
    {
        iconIndex = 0;
        flags = ISIOI.ISIOI_ICONFILE | ISIOI.ISIOI_ICONINDEX;

        try
        {
            var iconPath = GetIconPath("badge-failed.ico");
            var chars = iconPath.ToCharArray();
            Marshal.Copy(chars, 0, iconFileBuffer, Math.Min(chars.Length, iconFileBufferSize - 1));
            Marshal.WriteInt16(iconFileBuffer, chars.Length * 2, 0);
            return HResults.S_OK;
        }
        catch
        {
            return HResults.E_FAIL;
        }
    }

    public int GetPriority(out int priority)
    {
        priority = 12;
        return HResults.S_OK;
    }

    private static string GetIconPath(string iconName)
    {
        var appData = Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData);
        return Path.Combine(appData, "Doclayer", "icons", iconName);
    }
}

#region COM Interface

[ComImport]
[InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
[Guid("0C6C4200-C589-11D0-999A-00C04FD655E1")]
public interface IShellIconOverlayIdentifier
{
    [PreserveSig]
    int IsMemberOf([MarshalAs(UnmanagedType.LPWStr)] string path, uint attributes);

    [PreserveSig]
    int GetOverlayInfo(IntPtr iconFileBuffer, int iconFileBufferSize, out int iconIndex, out uint flags);

    [PreserveSig]
    int GetPriority(out int priority);
}

public static class ISIOI
{
    public const uint ISIOI_ICONFILE = 0x00000001;
    public const uint ISIOI_ICONINDEX = 0x00000002;
}

#endregion
