import SwiftUI
import WebKit

@main
struct DynamicIslandIOSApp: App {
    var body: some Scene {
        WindowGroup {
            SimulatorWebView()
                .ignoresSafeArea()
                .preferredColorScheme(.dark)
        }
    }
}

struct SimulatorWebView: UIViewRepresentable {
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView(frame: .zero)
        webView.isOpaque = false
        webView.backgroundColor = .black
        webView.scrollView.backgroundColor = .black
        webView.scrollView.bounces = false
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.loadHTMLString(Self.pageHTML, baseURL: nil)
        return webView
    }
    func updateUIView(_ uiView: WKWebView, context: Context) {}

    static let pageHTML = """
<!DOCTYPE html>
<html lang="ru">
<head>
<meta charset="UTF-8">
<title>Dynamic Island Simulator</title>
<meta name="claude:search" content="Interactive web demo that simulates an iPhone Dynamic Island pill at the top of the screen, with buttons to trigger music, timer, call, notification and a red pulsing air-raid-alert (Kyiv) demo state, each with its own smooth morph animation. Looks like a dark phone lock screen with a floating black capsule. Also known as: dynamic island emulator, pseudo dynamic island, iPhone notch animation demo, повітряна тривога demo.">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<meta name="apple-mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-status-bar-style" content="black-translucent">
<style>
  :root{
    --bg1:#1b1024; --bg2:#0a0612; --pill-bg:#000000; --pill-text:#f5f5f7;
    --accent:#ff5fab; --accent2:#5fc8ff; --muted:#9a93a8; --btn-bg:#ffffff14;
    --btn-bg-hover:#ffffff26; --btn-text:#f5f5f7; color-scheme: dark;
  }
  @media (prefers-color-scheme: light){
    :root:not([data-theme="dark"]){
      --bg1:#dfe3f0; --bg2:#aeb6d6; --muted:#5a5570; --btn-bg:#00000012; --btn-bg-hover:#0000001e;
    }
  }
  *{box-sizing:border-box;}
  html,body{height:100%;}
  body{
    margin:0; font-family:-apple-system,BlinkMacSystemFont,"SF Pro Text",sans-serif;
    background:radial-gradient(circle at 50% -10%, var(--bg1), var(--bg2) 70%);
    color:var(--pill-text);
    padding-top:env(safe-area-inset-top,0px);
    padding-bottom:env(safe-area-inset-bottom,0px);
    min-height:100%; overflow-x:hidden;
    display:flex; flex-direction:column; align-items:center;
  }
  body::before{
    content:""; position:fixed; inset:0 0 auto; height:env(safe-area-inset-top,0px);
    background:var(--bg2); z-index:5;
  }

  .stage{ position:relative; width:100%; max-width:430px; height:150px; margin-top:calc(14px + env(safe-area-inset-top,0px)); flex-shrink:0; }

  .island{
    position:absolute; left:50%; top:0; transform:translateX(-50%);
    background:var(--pill-bg); border-radius:999px;
    width:126px; height:37px;
    box-shadow:0 6px 18px rgba(0,0,0,.45);
    display:flex; align-items:center; justify-content:center; gap:8px;
    overflow:hidden; white-space:nowrap;
    transition: width .55s cubic-bezier(.32,.9,.3,1.25), height .55s cubic-bezier(.32,.9,.3,1.25), border-radius .4s ease;
  }
  .island .cam{ width:10px; height:10px; border-radius:50%; background:#111; box-shadow: inset 0 0 0 1px #2c2c2e; flex-shrink:0; }
  .island .content{ display:flex; align-items:center; gap:10px; opacity:0; transition:opacity .25s ease .15s; font-size:13px; }
  .island.show-content .content{ opacity:1; }

  .island.music{ width:210px; height:44px; }
  .island.call{ width:290px; height:56px; border-radius:30px; }
  .island.alert{ width:250px; height:50px; border-radius:26px; }
  .island.timer{ width:150px; height:40px; }
  .island.siren{ width:300px; height:58px; border-radius:30px; background:#2b0000; animation: glow 1s ease-in-out infinite; }
  @keyframes glow{ 0%,100%{ box-shadow:0 6px 18px rgba(0,0,0,.45), 0 0 0 0 rgba(255,59,48,.55);} 50%{ box-shadow:0 6px 18px rgba(0,0,0,.45), 0 0 22px 6px rgba(255,59,48,.55);} }
  .island.siren .content{ color:#ff6b61; font-weight:700; letter-spacing:.2px; }

  .eq{ display:flex; align-items:flex-end; gap:2px; height:14px; }
  .eq span{ width:2.5px; background:var(--accent2); border-radius:2px; animation:bounce 1s ease-in-out infinite; }
  .eq span:nth-child(2){ animation-delay:.15s;} .eq span:nth-child(3){ animation-delay:.3s;} .eq span:nth-child(4){ animation-delay:.45s;}
  @keyframes bounce{ 0%,100%{height:4px;} 50%{height:14px;} }

  .island .icon{ font-size:16px; }
  .island button.mini{
    border:none; background:#ffffff22; color:#fff; border-radius:50%; width:26px; height:26px;
    display:flex; align-items:center; justify-content:center; font-size:12px; cursor:pointer;
  }
  .island.call button.mini{ width:28px; height:28px; }
  .island.call .accept{ background:#34c759; } .island.call .decline{ background:#ff453a; }

  h1{ font-size:17px; font-weight:600; margin:18px 0 2px; text-align:center; }
  p.sub{ color:var(--muted); font-size:13px; margin:0 0 22px; text-align:center; max-width:320px; padding:0 20px; }

  .controls{
    display:grid; grid-template-columns:1fr 1fr; gap:10px; width:100%; max-width:380px; padding:0 20px 24px;
  }
  .controls button{
    padding:13px 10px; border-radius:14px; border:none; background:var(--btn-bg); color:var(--btn-text);
    font-size:14px; font-weight:500; cursor:pointer; transition:background .15s ease, transform .1s ease;
  }
  .controls button:active{ transform:scale(.96); background:var(--btn-bg-hover); }

  footer{ margin-top:auto; padding:16px 20px calc(16px + env(safe-area-inset-bottom,0px)); color:var(--muted); font-size:11.5px; text-align:center; max-width:360px; }
</style>
</head>
<body>

  <div class="stage">
    <div class="island" id="island">
      <div class="cam"></div>
      <div class="content" id="islandContent"></div>
    </div>
  </div>

  <h1>Dynamic Island Simulator</h1>
  <p class="sub">Демо-анимации в стиле Dynamic Island. Работает внутри страницы — жми кнопки ниже, чтобы вызвать разные состояния.</p>

  <div class="controls">
    <button onclick="showMusic()">🎵 Музыка</button>
    <button onclick="showTimer()">⏱ Таймер</button>
    <button onclick="showCall()">📞 Звонок</button>
    <button onclick="showAlert()">🔔 Уведомление</button>
    <button onclick="showSiren()" style="grid-column:1 / -1; background:#ff3b3022; color:#ff6b61; font-weight:700;">🚨 Тривога (демо, Київ)</button>
  </div>

  <footer>Это браузерная симуляция поверх страницы, а не системный Dynamic Island — iOS не даёт сторонним сайтам и приложениям рисовать поверх статус-бара без джейлбрейка. Кнопка «Тривога» — демо-анимация, она не подключена к реальным данным о воздушной тревоге. Для настоящих оповещений об атаках используй официальные источники («Київ цифровий» и т.п.) — они шлют системные пуши даже при заблокированном экране, чего веб-страница не умеет.</footer>

<script>
const island = document.getElementById('island');
const content = document.getElementById('islandContent');
let revertTimer = null;
island.addEventListener('click', ()=>{
  if(island.classList.contains('siren')){
    island.classList.remove('show-content');
    setTimeout(()=>{ island.className='island'; content.innerHTML=''; }, 200);
  }
});

function setState(cls, html, autoRevertMs){
  clearTimeout(revertTimer);
  island.className = 'island';
  content.innerHTML = '';
  void island.offsetWidth; // restart transition
  island.classList.add(cls);
  setTimeout(()=>{ content.innerHTML = html; island.classList.add('show-content'); }, 180);
  if(autoRevertMs){
    revertTimer = setTimeout(()=>{
      island.classList.remove('show-content');
      setTimeout(()=>{ island.className='island'; content.innerHTML=''; }, 200);
    }, autoRevertMs);
  }
}

function showMusic(){
  setState('music', `
    <span class="eq"><span></span><span></span><span></span><span></span></span>
    <span>Трек играет</span>
    <button class="mini" onclick="event.stopPropagation()">⏸</button>
  `, 6000);
}

function showTimer(){
  let s = 10;
  setState('timer', `<span class="icon">⏱</span><span id="t">00:${s}</span>`);
  const int = setInterval(()=>{
    s--;
    const el = document.getElementById('t');
    if(el) el.textContent = '00:' + String(Math.max(s,0)).padStart(2,'0');
    if(s<=0){
      clearInterval(int);
      island.classList.remove('show-content');
      setTimeout(()=>{ island.className='island'; content.innerHTML=''; }, 200);
    }
  }, 1000);
}

function showCall(){
  setState('call', `
    <span class="icon">📱</span>
    <span>Входящий звонок</span>
    <button class="mini decline" onclick="island.className='island';content.innerHTML=''">✕</button>
    <button class="mini accept" onclick="island.className='island';content.innerHTML=''">✓</button>
  `);
}

function showAlert(){
  setState('alert', `<span class="icon">🔔</span><span>Новое уведомление</span>`, 3500);
}

function showSiren(){
  setState('siren', `<span class="icon">🚨</span><span>ПОВІТРЯНА ТРИВОГА — Київ</span>`);
}
</script>
</body>
</html>

"""
}
