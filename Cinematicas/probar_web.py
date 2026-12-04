"""Isolated headless Chrome smoke test using its public DevTools protocol.
Run with python -i to inspect screenshots and exercise the canvas interactively.
No existing browser profile or tab is opened or modified.
"""
import atexit,base64,json,pathlib,socket,subprocess,tempfile,time
import requests,websocket
ROOT=pathlib.Path(__file__).resolve().parent
CACHE=pathlib.Path.home()/'.cache/guardian-audiovisual'
CACHE.mkdir(parents=True,exist_ok=True)
profile=tempfile.TemporaryDirectory(prefix='chrome-qa-',dir=CACHE)
assert pathlib.Path(profile.name).resolve().is_relative_to(CACHE.resolve())
sock=socket.socket();sock.bind(('127.0.0.1',0));port=sock.getsockname()[1];sock.close()
chrome_log=(CACHE/'chrome-web-qa.log').open('w',encoding='utf-8')
chrome=subprocess.Popen(['C:/Program Files/Google/Chrome/Application/chrome.exe','--headless=new','--no-first-run','--no-default-browser-check','--mute-audio',f'--remote-debugging-port={port}','--remote-debugging-address=127.0.0.1',f'--user-data-dir={profile.name}','--window-size=1280,720','about:blank'],stdout=chrome_log,stderr=subprocess.STDOUT,creationflags=subprocess.CREATE_NO_WINDOW)
errors=[];events=[];counter=0;connection=None

def command(method,params=None):
    global counter
    counter+=1;request_id=counter
    connection.send(json.dumps({'id':request_id,'method':method,'params':params or {}}))
    while True:
        response=json.loads(connection.recv())
        if response.get('method') in ['Runtime.exceptionThrown','Runtime.consoleAPICalled']:
            events.append(response)
            if response['method']=='Runtime.exceptionThrown' or response.get('params',{}).get('type')=='error':errors.append(response)
        if response.get('id')==request_id:
            if 'error' in response:raise RuntimeError(response['error'])
            return response.get('result',{})

def visible_state():
    expression="JSON.stringify({status:document.getElementById('status')?.innerText||'',loading:!!document.getElementById('status'),canvas:!!document.getElementById('canvas'),title:document.title})"
    return json.loads(command('Runtime.evaluate',{'expression':expression,'returnByValue':True})['result']['value'])

def snapshot(name):
    result=command('Page.captureScreenshot',{'format':'png'})
    destination=ROOT/f'Evidencias/web_{name}.png'
    destination.write_bytes(base64.b64decode(result['data']))
    print('SCREENSHOT',destination,visible_state(),'errors',len(errors),flush=True)

def click(x,y):
    command('Input.dispatchMouseEvent',{'type':'mousePressed','x':x,'y':y,'button':'left','clickCount':1})
    command('Input.dispatchMouseEvent',{'type':'mouseReleased','x':x,'y':y,'button':'left','clickCount':1})

def key(name,code,number):
    for kind in ['rawKeyDown','keyUp']:command('Input.dispatchKeyEvent',{'type':kind,'key':name,'code':code,'windowsVirtualKeyCode':number,'nativeVirtualKeyCode':number})

def wait_ready(timeout=180):
    deadline=time.monotonic()+timeout
    while time.monotonic()<deadline:
        state=visible_state()
        if state['canvas'] and not state['loading']:return
        time.sleep(.5)
    raise TimeoutError(visible_state())

def close():
    try:
        if connection:command('Browser.close')
    except Exception:pass
    try:chrome.wait(timeout=10)
    except subprocess.TimeoutExpired:chrome.terminate()
    chrome_log.close()
    if pathlib.Path(profile.name).resolve().is_relative_to(CACHE.resolve()):
        try:profile.cleanup()
        except PermissionError:pass

atexit.register(close)
deadline=time.monotonic()+60
while True:
    try:
        tabs=requests.get(f'http://127.0.0.1:{port}/json',timeout=2).json()
        candidates=[t for t in tabs if t.get('type')=='page' and t.get('url')=='about:blank']
        if len(candidates)==1:break
    except requests.RequestException:pass
    if time.monotonic()>deadline:raise TimeoutError('Chrome DevTools did not start')
    time.sleep(.2)
connection=websocket.create_connection(candidates[0]['webSocketDebuggerUrl'],timeout=120,suppress_origin=True)
command('Page.enable');command('Runtime.enable')
command('Emulation.setDeviceMetricsOverride',{'width':1280,'height':720,'deviceScaleFactor':1,'mobile':False})
command('Page.navigate',{'url':'http://127.0.0.1:8767/index.html'})
wait_ready();time.sleep(1);snapshot('menu')
print('Chrome aislado listo; helpers: click(x,y), key(name,code,keycode), snapshot(name), visible_state(), errors, close()',flush=True)
