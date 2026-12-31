"""Validate the Windows network-isolation token of a known test process."""
import sys
from tool.verification.isolated_windows import kernel, security, c, P, w, check


def confirm(pid):
    process=kernel.OpenProcess(0x1000,0,int(pid))
    check(process)
    try:
        token=P()
        check(security.OpenProcessToken(P(process),8,c.byref(token)))
        try:
            used=w.DWORD()
            app=w.DWORD()
            check(security.GetTokenInformation(token,29,c.byref(app),4,c.byref(used)))
            buf=c.create_string_buffer(65536)
            check(security.GetTokenInformation(token,30,buf,len(buf),c.byref(used)))
            count=w.DWORD.from_buffer(buf).value
            print('pid',pid,'isAppContainer',app.value,'capabilities',count,flush=True)
            if count or app.value!=1:
                raise RuntimeError("Expected a capability-free AppContainer")
        finally:
            kernel.CloseHandle(token)
    finally:
        kernel.CloseHandle(P(process))


if __name__=='__main__':
    if len(sys.argv)<2:
        raise ValueError('Expected sandbox process ids')
    for item in sys.argv[1:]:
        confirm(item)
