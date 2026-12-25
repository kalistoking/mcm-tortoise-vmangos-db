"""Two installs may read one database checkout at the same time: setup_databases.ps1 reads its update files while
another run's client has them as redirected input. No database is used."""
import hashlib
import os
import re
import shutil
import subprocess
import tempfile
import unittest

SCRIPT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "sql", "setup_databases.ps1")
POWERSHELL = shutil.which("powershell")


@unittest.skipUnless(os.name == "nt" and POWERSHELL, "needs Windows PowerShell")
class SharedUpdateFile(unittest.TestCase):
    def test_read_and_hash_while_another_client_reads(self):
        with open(SCRIPT, encoding="utf-8-sig") as handle:
            text = handle.read()
        functions = "".join(re.search(r"^function %s\(.*?^}\n" % name, text, re.S | re.M).group(0)
                            for name in ("Read-SharedText", "Get-UpdateHashes"))
        with tempfile.TemporaryDirectory() as tmp:
            update = os.path.join(tmp, "update.sql")
            with open(update, "wb") as handle:
                handle.write(b"SELECT 1;\n")
            script = os.path.join(tmp, "t.ps1")
            with open(script, "w", encoding="utf-8-sig") as handle:
                handle.write("$ErrorActionPreference = 'Stop'\n" + functions +
                             "$f = Join-Path $PSScriptRoot 'update.sql'\n"
                             "$other = Start-Process cmd -ArgumentList '/c', 'ping -n 6 127.0.0.1 >NUL' "
                             "-RedirectStandardInput $f -NoNewWindow -PassThru\n"
                             "try { Write-Output @(Get-UpdateHashes $f)[0]; Write-Output (Read-SharedText $f).Trim() } "
                             "finally { $other.WaitForExit() }\n")
            done = subprocess.run([POWERSHELL, "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", script],
                                  capture_output=True, text=True, timeout=60)
        self.assertEqual(0, done.returncode, done.stdout + done.stderr)
        self.assertEqual([hashlib.sha256(b"SELECT 1;\n").hexdigest(), "SELECT 1;"], done.stdout.split("\n")[:2])


if __name__ == "__main__":
    unittest.main()
