// gg-jschost · proces x86_64 NATIV (fără HAO) care rulează JavaScript prin JavaScriptCore.framework, ca OCC/WebView.
#include <JavaScriptCore/JavaScriptCore.h>
#include <stdio.h>
int main(int argc, char **argv) {
  const char *src = argc > 1 ? argv[1] :
    "var s=0; for (var i=0;i<3000000;i++){ s+=Math.random()*i; if(/a(b+)c/.test('xabbbc'+i)) s+=1; } 'gg-js-ok '+(s>0)";
  JSGlobalContextRef ctx = JSGlobalContextCreate(NULL);
  JSStringRef code = JSStringCreateWithUTF8CString(src); JSValueRef exc = NULL;
  JSValueRef v = JSEvaluateScript(ctx, code, NULL, NULL, 1, &exc);
  JSStringRef s = JSValueToStringCopy(ctx, exc ? exc : v, NULL); char buf[256]; JSStringGetUTF8CString(s, buf, sizeof buf);
  printf("%s%s\n", exc ? "excepție: " : "", buf); return exc ? 2 : 0;
}
