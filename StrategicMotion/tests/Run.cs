using System;
using System.Runtime.InteropServices;
public static class Lua {
 [DllImport(@"C:\Program Files (x86)\Steam\steamapps\common\Sid Meier's Civilization V\lua51_Win32.dll", CallingConvention=CallingConvention.Cdecl)] public static extern IntPtr luaL_newstate();
 [DllImport(@"C:\Program Files (x86)\Steam\steamapps\common\Sid Meier's Civilization V\lua51_Win32.dll", CallingConvention=CallingConvention.Cdecl)] public static extern void luaL_openlibs(IntPtr L);
 [DllImport(@"C:\Program Files (x86)\Steam\steamapps\common\Sid Meier's Civilization V\lua51_Win32.dll", CallingConvention=CallingConvention.Cdecl)] public static extern int luaL_loadstring(IntPtr L,string s);
 [DllImport(@"C:\Program Files (x86)\Steam\steamapps\common\Sid Meier's Civilization V\lua51_Win32.dll", CallingConvention=CallingConvention.Cdecl)] public static extern int lua_pcall(IntPtr L,int a,int b,int c);
 [DllImport(@"C:\Program Files (x86)\Steam\steamapps\common\Sid Meier's Civilization V\lua51_Win32.dll", CallingConvention=CallingConvention.Cdecl)] public static extern IntPtr lua_tolstring(IntPtr L,int i,IntPtr n);
 [DllImport(@"C:\Program Files (x86)\Steam\steamapps\common\Sid Meier's Civilization V\lua51_Win32.dll", CallingConvention=CallingConvention.Cdecl)] public static extern void lua_close(IntPtr L);
 public static int Main(){
    var l=luaL_newstate();
    try {
        luaL_openlibs(l);
        if(luaL_loadstring(l,"dofile('tests/test.lua')")!=0 || lua_pcall(l,0,0,0)!=0){
            Console.Error.WriteLine(Marshal.PtrToStringAnsi(lua_tolstring(l,-1,IntPtr.Zero)));
            return 1;
        }
        Console.WriteLine("Lua tests passed");
        return 0;
    } finally {lua_close(l);}
 }
}
