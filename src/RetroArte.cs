using System;
using System.IO;
using System.Diagnostics;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Windows.Forms;

[assembly: AssemblyTitle("RetroArte")]
[assembly: AssemblyDescription("Frontend de Emulação ARTEFACTHO RETRO")]
[assembly: AssemblyConfiguration("")]
[assembly: AssemblyCompany("ARTEFACTHO")]
[assembly: AssemblyProduct("RetroArte")]
[assembly: AssemblyCopyright("Copyright © Artefactho 2026")]
[assembly: AssemblyTrademark("Artefactho")]
[assembly: AssemblyCulture("")]
[assembly: AssemblyVersion("1.0.0.0")]
[assembly: AssemblyFileVersion("1.0.0.0")]

namespace RetroArte
{
    static class Program
    {
        [DllImport("user32.dll")]
        private static extern bool SetProcessDPIAware();

        [STAThread]
        static int Main(string[] args)
        {
            try
            {
                if (Environment.OSVersion.Version.Major >= 6)
                {
                    SetProcessDPIAware();
                }
            }
            catch { }

            string baseDir = AppDomain.CurrentDomain.BaseDirectory;
            string esDir = Path.Combine(baseDir, "emulationstation");
            string esExe = Path.Combine(esDir, "emulationstation.exe");

            if (!File.Exists(esExe))
            {
                MessageBox.Show(
                    "O executável principal do frontend não foi encontrado em:\n" + esExe,
                    "RetroArte - Erro de Inicialização",
                    MessageBoxButtons.OK,
                    MessageBoxIcon.Error
                );
                return 1;
            }

            try
            {
                ProcessStartInfo psi = new ProcessStartInfo();
                psi.FileName = esExe;
                psi.WorkingDirectory = esDir;
                psi.UseShellExecute = false;

                if (args != null && args.Length > 0)
                {
                    psi.Arguments = string.Join(" ", args);
                }

                using (Process proc = Process.Start(psi))
                {
                    if (proc != null)
                    {
                        proc.WaitForExit();
                        return proc.ExitCode;
                    }
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show(
                    "Falha ao iniciar o RetroArte:\n" + ex.Message,
                    "RetroArte - Erro",
                    MessageBoxButtons.OK,
                    MessageBoxIcon.Error
                );
                return 2;
            }

            return 0;
        }
    }
}
