"""Use the actual release-test handler with an in-memory request transport."""
import unittest,urllib.request,urllib.error,urllib.parse,io,http.server
from unittest.mock import patch
suite=unittest.defaultTestLoader.discover('release/tests',pattern='test_release_test.py')
class Server:
 def __init__(self,address,handler):
  self.server_address=('127.0.0.1',12345)
  self.handler=handler
  global current
  current=self
 def serve_forever(self):pass
 def shutdown(self):pass
 def server_close(self):pass
class Request:
 def __init__(self,path):
  self.out=io.BytesIO()
  self.body=io.BytesIO(('GET '+path+' HTTP/1.0\r\nHost: localhost\r\n\r\n').encode())
 def sendall(self,data):self.out.write(data)
 def makefile(self,*a):return self.body
def get(url,*a,**kw):
 assert url.startswith('http://127.0.0.1:12345/')
 req=Request(urllib.parse.urlsplit(url).path)
 current.handler(req,('127.0.0.1',23456),current)
 header,body=req.out.getvalue().split(b'\r\n\r\n',1)
 code=int(header.split()[1])
 if code!=200:raise urllib.error.HTTPError(url,code,'response',{},None)
 return io.BytesIO(body)
with patch.object(http.server,'ThreadingHTTPServer',Server),patch.object(urllib.request,'urlopen',get):
 result=unittest.TextTestRunner(verbosity=2).run(suite)
 if not result.wasSuccessful() or result.testsRun!=10 or result.skipped:raise SystemExit(1)
