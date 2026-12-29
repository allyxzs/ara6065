# Urban Water & Floods Curator (ARA 6065) - Home emergency-kit organizer
# Local-first Crystal agent: core + CLI + stdlib HTTP server on 127.0.0.1:60650.
# Educational, local-first tool: no accounts, no tracking, nothing leaves this device; no data about neighbors or your home is sent anywhere. It does not replace a qualified professional or emergency services and gives no personalized health or safety recommendation. Health and emergencies are educational only: in an emergency, call the emergency services. It does not replace Civil Defense or emergency services: in a flood, follow official guidance and never cross flooded streets.
require "http/server"
require "json"

module Ara6065
  VERSION         = "0.1.0"
  PORT            = 60650
  NAME_EN         = "Urban Water & Floods Curator"
  NAME_PT         = "Curador de Águas e Enchentes Urbanas"
  NAME_ES         = "Curador de Aguas e Inundaciones Urbanas"
  DEFAULTS        = [42.0, 15.0, 3.0, 9.0]
  VARIANT_FACTORS = [0.85, 1.0, 1.2, 1.45, 0.7]

  # Pure core. a = planned total, b = already done, c = pace per period,
  # d = periods left, variant = pace factor index (0..4).
  # Returns [remaining, needed per period, projected total, progress %].
  def self.calculate(a : Float64, b : Float64, c : Float64, d : Float64, variant : Int32 = 1) : Array(Float64)
    raise ArgumentError.new("inputs must be >= 0") if [a, b, c, d].any? { |x| x < 0 }
    raise ArgumentError.new("variant must be 0..4") unless (0..4).includes?(variant)
    f = VARIANT_FACTORS[variant]
    remaining = [a - b, 0.0].max
    projected = b + c * f * d
    projected = [projected, a].min if a > 0
    [remaining, d > 0 ? remaining / d : 0.0, projected, a > 0 ? b / a * 100.0 : 0.0]
  end

  def self.demo : Array(Float64)
    calculate(DEFAULTS[0], DEFAULTS[1], DEFAULTS[2], DEFAULTS[3], 1)
  end

  def self.result_json(values : Array(Float64), inputs : Array(Float64) = DEFAULTS) : String
    JSON.build do |json|
      json.object do
        json.field "agent", "ara6065"
        json.field "name", NAME_EN
        json.field "inputs", inputs
        json.field "result", values.map { |v| v.round(2) }
      end
    end
  end

  # Deterministic SVG bar chart of the projected total across the 5 paces.
  def self.grafico_svg : String
    values = (0..4).map { |v| calculate(DEFAULTS[0], DEFAULTS[1], DEFAULTS[2], DEFAULTS[3], v)[2] }
    max = values.max
    max = 1.0 if max <= 0
    bars = String.build do |io|
      values.each_with_index do |v, i|
        h = (v / max * 180).round(1)
        x = 60 + i * 110
        io << %(<rect x="#{x}" y="#{220 - h}" width="70" height="#{h}" rx="8" fill="#fb7185"/>)
        io << %(<text x="#{x + 35}" y="245" fill="#e8edf2" font-size="15" text-anchor="middle">#{v.round(2)}</text>)
      end
    end
    <<-SVG
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 640 270" width="640" height="270">
    <rect width="640" height="270" fill="#0b0f14"/>
    <text x="60" y="36" fill="#f4f6f8" font-size="20" font-family="sans-serif">ARA 6065 - projected total by pace</text>
    #{bars}</svg>
    SVG
  end

  PAGE = <<-'HTML'
<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Urban Water & Floods Curator · ARA 6065</title><style>
:root{--acc:#fb7185;--bg:#0b0f14;--card:rgba(255,255,255,.055);--line:rgba(255,255,255,.14);--txt:#f4f6f8;--mut:#a7b3c0}
*{box-sizing:border-box}body{margin:0;font-family:system-ui,-apple-system,'Segoe UI',sans-serif;background:radial-gradient(900px 500px at 85% -10%,#fb718533,transparent),var(--bg);color:var(--txt);padding:22px}
.wrap{max-width:1120px;margin:0 auto;display:grid;gap:18px}header,.panel,.hero,.notes{background:var(--card);border:1px solid var(--line);border-radius:26px;padding:24px;backdrop-filter:blur(10px)}
h1{margin:.2em 0;font-size:clamp(26px,4.5vw,44px);line-height:1.05}.tag{color:var(--mut);max-width:62ch}.pill{display:inline-block;border:1px solid var(--acc);color:var(--acc);border-radius:999px;padding:4px 12px;font-size:13px;font-weight:700;letter-spacing:.06em}
.langs{display:flex;gap:8px;flex-wrap:wrap;margin-top:14px}.langs button{background:transparent;color:var(--txt);border:1px solid var(--line);border-radius:999px;padding:7px 16px;cursor:pointer;font-weight:700}.langs button.on{background:var(--acc);color:#10131a;border-color:var(--acc)}
label{display:block;margin:14px 0;color:var(--mut);font-size:14px}input,select{width:100%;margin-top:6px;background:rgba(0,0,0,.35);border:1px solid var(--line);border-radius:14px;color:var(--txt);padding:12px;font-size:17px}
.big{font-size:clamp(44px,8vw,76px);font-weight:850;color:var(--acc);line-height:1}.stats{display:grid;gap:14px;margin-top:16px}.stat{background:rgba(0,0,0,.28);border:1px solid var(--line);border-radius:20px;padding:16px}.stat span{color:var(--mut);font-size:13px;display:block;min-height:2.4em}.stat strong{font-size:28px}
.bar{height:8px;background:rgba(255,255,255,.1);border-radius:99px;margin-top:10px;overflow:hidden}.bar i{display:block;height:100%;background:linear-gradient(90deg,var(--acc),#fff8);width:40%;transition:width .35s}
.notes li{margin:9px 0;color:var(--mut)}footer{color:var(--mut);text-align:center;padding:20px;font-size:14px}.motif{float:right;opacity:.95}
button{font:inherit}#expbtn{background:var(--acc);color:#10131a;border:0;border-radius:999px;padding:9px 18px;font-weight:800;cursor:pointer}
.wrap{grid-template-columns:1fr 1fr;grid-template-areas:'head head' 'panel hero' 'notes notes'}header{grid-area:head}.panel{grid-area:panel}.hero{grid-area:hero;background:linear-gradient(160deg,rgba(255,255,255,.09),rgba(255,255,255,.03))}.notes{grid-area:notes}.stats{grid-template-columns:repeat(2,1fr)}.stat{aspect-ratio:1.35;display:flex;flex-direction:column;justify-content:center;border-top:5px solid var(--acc)}@media(max-width:820px){.wrap{grid-template-columns:1fr;grid-template-areas:'head' 'panel' 'hero' 'notes'}}
:focus-visible{outline:3px solid var(--acc);outline-offset:3px;border-radius:6px}
.skip{position:absolute;left:-9999px;top:0;background:var(--acc);color:#10131a;padding:12px 20px;border-radius:0 0 14px 0;font-weight:800;z-index:9}
.skip:focus{left:0}
@media (prefers-reduced-motion:reduce){*{transition:none!important;animation:none!important}}
</style></head><body><a class="skip" href="#tool" data-i18n="skip"></a><div class="wrap">
<header><div class="motif"><svg viewBox="0 0 120 120" width="110" height="110" role="img" aria-label="Urban Water & Floods Curator motif"><rect x="26" y="40" width="68" height="56" rx="10" fill="none" stroke="#fb7185" stroke-width="6"/><path d="M46 40 v-8 a14 10 0 0 1 28 0 v8 M60 54 v28 M46 68 h28" fill="none" stroke="#fb7185" stroke-width="6" stroke-linecap="round"/></svg></div><span class="pill">ARA 6065 · CRYSTAL</span>
<h1 data-i18n="name"></h1><p class="tag" data-i18n="tag"></p>
<div class="langs"><button data-lang="en">EN</button><button data-lang="pt">PT</button><button data-lang="es">ES</button></div></header>
<main id="tool" style="display:contents"><section class="panel" aria-label="inputs"><label><span data-i18n="variant"></span><select id="variant"><option value="0" data-i18n="var0"></option><option value="1" data-i18n="var1"></option><option value="2" data-i18n="var2"></option><option value="3" data-i18n="var3"></option><option value="4" data-i18n="var4"></option></select></label><label><span data-i18n="in0"></span><input id="in0" type="number" step="any" min="0" value="42.0"></label><label><span data-i18n="in1"></span><input id="in1" type="number" step="any" min="0" value="15.0"></label><label><span data-i18n="in2"></span><input id="in2" type="number" step="any" min="0" value="3.0"></label><label><span data-i18n="in3"></span><input id="in3" type="number" step="any" min="0" value="9.0"></label></section>
<section class="hero"><span class="pill" data-i18n="result"></span><div class="big" id="big" aria-live="polite">–</div>
<div class="stats"><div class="stat"><span data-i18n="out0"></span><strong id="out0">–</strong><div class="bar"><i id="bar0"></i></div></div><div class="stat"><span data-i18n="out1"></span><strong id="out1">–</strong><div class="bar"><i id="bar1"></i></div></div><div class="stat"><span data-i18n="out2"></span><strong id="out2">–</strong><div class="bar"><i id="bar2"></i></div></div><div class="stat"><span data-i18n="out3"></span><strong id="out3">–</strong><div class="bar"><i id="bar3"></i></div></div></div></section>
<section class="notes"><h2 data-i18n="notes"></h2><ul><li data-i18n="note0"></li><li data-i18n="note1"></li><li data-i18n="note2"></li><li data-i18n="note3"></li></ul>
<p class="tag" data-i18n="a11y"></p><p class="tag"><strong data-i18n="limits"></strong></p><p><button type="button" id="expbtn" data-i18n="exp"></button> <label style="display:inline-block"><span data-i18n="imp"></span> <input type="file" id="impfile" accept="application/json" style="width:auto"></label></p><p class="tag"><span data-i18n="local"></span> · <span data-i18n="api"></span>: <code>/api/health</code> <code>/api/demo</code> <code>POST /api/calculate</code></p></section>
</main></div><footer>ARA 6065 · Urban Water & Floods Curator · 127.0.0.1:60650</footer>
<script>
var I18N={"en": {"name": "Urban Water & Floods Curator", "tag": "Home emergency-kit organizer", "limits": "Educational, local-first tool: no accounts, no tracking, nothing leaves this device; no data about neighbors or your home is sent anywhere. It does not replace a qualified professional or emergency services and gives no personalized health or safety recommendation. Health and emergencies are educational only: in an emergency, call the emergency services. It does not replace Civil Defense or emergency services: in a flood, follow official guidance and never cross flooded streets.", "local": "Local-first · no account · neighbor and home data never leave this device", "a11y": "This page is an example: measured accent contrast 7.1:1 on the background, full keyboard navigation, visible focus, alt text and reduced-motion support.", "calc": "Calculate", "variant": "Pace / variant", "result": "Result", "notes": "City notes", "exp": "Export my data (JSON)", "imp": "Import data (JSON)", "skip": "Skip to the tool", "api": "API on this port", "note2": "Progress is information, not pressure: a slower city week is data for the plan, and real life sets the pace before any deadline.", "note3": "Everything stays on this device: export a local JSON backup you control; nothing about your neighbors, your home or you is sent anywhere.", "note0": "Water, light, documents in a waterproof pouch, medicines and chargers: check expiry dates on a calm day, not during the storm.", "note1": "A kit supports your household for hours, it does not replace official guidance: in an emergency call the emergency services and follow Civil Defense instructions.", "in0": "Emergency-kit items to organize", "out0": "Items still to organize", "in1": "Items already packed and checked", "out1": "Needed per week", "in2": "Items checked per week", "out2": "Projected items ready", "in3": "Weeks of kit review", "out3": "Kit readiness (%)", "var0": "Gentle pace", "var1": "Base pace", "var2": "Focused pace", "var3": "Intensive pace", "var4": "Light week pace"}, "pt": {"name": "Curador de Águas e Enchentes Urbanas", "tag": "Organizador de kit de emergência doméstica", "limits": "Ferramenta educativa e local: sem contas, sem rastreamento, nada sai deste aparelho e nenhum dado de vizinhos ou da sua casa é enviado a lugar nenhum. Não substitui profissional habilitado nem serviços de emergência e não dá recomendação personalizada de saúde ou segurança. Saúde e emergência são só educativos: em emergência, ligue para os serviços de emergência. Não substitui a Defesa Civil nem os serviços de emergência: em enchente, siga as orientações oficiais e nunca atravesse ruas alagadas.", "local": "Local e privado · sem conta · dados de vizinhos e da casa nunca saem deste aparelho", "a11y": "Esta página é exemplo: contraste medido do destaque de 7.1:1 sobre o fundo, navegação completa por teclado, foco visível, textos alternativos e suporte a movimento reduzido.", "calc": "Calcular", "variant": "Ritmo / variante", "result": "Resultado", "notes": "Notas da cidade", "exp": "Exportar meus dados (JSON)", "imp": "Importar dados (JSON)", "skip": "Pular para a ferramenta", "api": "API nesta porta", "note2": "Progresso é informação, não pressão: uma semana de cidade mais lenta é dado para o plano, e a vida real dita o ritmo antes de qualquer prazo.", "note3": "Tudo fica neste aparelho: exporte um backup JSON local sob seu controle; nada sobre seus vizinhos, sua casa ou você é enviado a lugar nenhum.", "note0": "Água, lanterna, documentos em capa impermeável, remédios e carregadores: confira validades num dia calmo, não durante a tempestade.", "note1": "O kit sustenta a casa por horas, não substitui orientação oficial: em emergência, ligue para os serviços de emergência e siga a Defesa Civil.", "in0": "Itens do kit de emergência a organizar", "out0": "Itens que faltam organizar", "in1": "Itens já guardados e conferidos", "out1": "Necessário por semana", "in2": "Itens conferidos por semana", "out2": "Projeção de itens prontos", "in3": "Semanas de revisão do kit", "out3": "Prontidão do kit (%)", "var0": "Ritmo gentil", "var1": "Ritmo base", "var2": "Ritmo focado", "var3": "Ritmo intensivo", "var4": "Ritmo de semana leve"}, "es": {"name": "Curador de Aguas e Inundaciones Urbanas", "tag": "Organizador del kit de emergencia doméstica", "limits": "Herramienta educativa y local: sin cuentas, sin rastreo, nada sale de este dispositivo y ningún dato de vecinos o de tu casa se envía a ningún lugar. No reemplaza a un profesional calificado ni a los servicios de emergencia y no da recomendación personalizada de salud o seguridad. Salud y emergencia son solo educativos: en una emergencia, llama a los servicios de emergencia. No reemplaza a la Defensa Civil ni a los servicios de emergencia: en una inundación, sigue las orientaciones oficiales y nunca cruces calles inundadas.", "local": "Local y privado · sin cuenta · los datos de vecinos y de la casa nunca salen de este dispositivo", "a11y": "Esta página es un ejemplo: contraste medido del acento de 7.1:1 sobre el fondo, navegación completa por teclado, foco visible, textos alternativos y soporte de movimiento reducido.", "calc": "Calcular", "variant": "Ritmo / variante", "result": "Resultado", "notes": "Notas de la ciudad", "exp": "Exportar mis datos (JSON)", "imp": "Importar datos (JSON)", "skip": "Saltar a la herramienta", "api": "API en este puerto", "note2": "El progreso es información, no presión: una semana de ciudad más lenta es un dato para el plan, y la vida real marca el ritmo antes que cualquier plazo.", "note3": "Todo queda en este dispositivo: exporta una copia JSON local bajo tu control; nada sobre tus vecinos, tu casa o ti se envía a ningún lugar.", "note0": "Agua, linterna, documentos en funda impermeable, medicamentos y cargadores: revisa vencimientos en un día calmo, no durante la tormenta.", "note1": "El kit sostiene la casa por horas, no reemplaza la orientación oficial: en una emergencia, llama a los servicios de emergencia y sigue a la Defensa Civil.", "in0": "Artículos del kit de emergencia por organizar", "out0": "Artículos que faltan organizar", "in1": "Artículos ya guardados y revisados", "out1": "Necesario por semana", "in2": "Artículos revisados por semana", "out2": "Proyección de artículos listos", "in3": "Semanas de revisión del kit", "out3": "Preparación del kit (%)", "var0": "Ritmo amable", "var1": "Ritmo base", "var2": "Ritmo enfocado", "var3": "Ritmo intensivo", "var4": "Ritmo de semana ligera"}};
var FACTORS=[0.85,1.0,1.2,1.45,0.7];
function compute(a,b,c,d,f){var rem=Math.max(a-b,0);return [rem,d>0?rem/d:0,a>0?Math.min(a,b+c*f*d):b+c*f*d,a>0?b/a*100:0];}
function fmt(x){return (Math.round(x*100)/100).toLocaleString(undefined,{maximumFractionDigits:2});}
function run(){var v=[0,1,2,3].map(function(j){return parseFloat(document.getElementById('in'+j).value)||0;});
var f=FACTORS[parseInt(document.getElementById('variant').value,10)];
var r=compute(v[0],v[1],v[2],v[3],f);var mx=Math.max.apply(null,r.map(Math.abs).concat([1]));
document.getElementById('big').textContent=fmt(r[0]);
r.forEach(function(x,j){document.getElementById('out'+j).textContent=fmt(x);
document.getElementById('bar'+j).style.width=Math.min(100,Math.abs(x)/mx*100)+'%';});}
function setLang(l){if(!I18N[l])l='en';document.documentElement.lang=l==='pt'?'pt-BR':l;
try{localStorage.setItem('ara6065-lang',l);}catch(e){}
document.querySelectorAll('[data-i18n]').forEach(function(el){var k=el.getAttribute('data-i18n');
if(I18N[l][k])el.textContent=I18N[l][k];});
document.querySelectorAll('[data-lang]').forEach(function(b){b.classList.toggle('on',b.getAttribute('data-lang')===l);});}
document.querySelectorAll('[data-lang]').forEach(function(b){b.addEventListener('click',function(){setLang(b.getAttribute('data-lang'));});});
[0,1,2,3].forEach(function(j){document.getElementById('in'+j).addEventListener('input',run);});
document.getElementById('variant').addEventListener('change',run);
document.getElementById('variant').value='1';
document.getElementById('expbtn').addEventListener('click',function(){
var data={agent:'ara6065',lang:document.documentElement.lang,variant:document.getElementById('variant').value,
inputs:[0,1,2,3].map(function(j){return parseFloat(document.getElementById('in'+j).value)||0;})};
var a=document.createElement('a');a.href=URL.createObjectURL(new Blob([JSON.stringify(data,null,2)],{type:'application/json'}));
a.download='ara6065-data.json';a.click();URL.revokeObjectURL(a.href);});
document.getElementById('impfile').addEventListener('change',function(ev){
var file=ev.target.files[0];if(!file)return;var rd=new FileReader();
rd.onload=function(){try{var data=JSON.parse(rd.result);
if(data.inputs)data.inputs.forEach(function(v,j){document.getElementById('in'+j).value=v;});
if(data.variant!==undefined)document.getElementById('variant').value=data.variant;
if(data.lang)setLang(data.lang.slice(0,2));run();}catch(e){}};
rd.readAsText(file);});
var saved='en';try{saved=localStorage.getItem('ara6065-lang')||'en';}catch(e){}
setLang(saved);run();
</script></body></html>
HTML

  private def self.num(value : JSON::Any) : Float64
    value.as_f? || value.as_i.to_f
  end

  def self.serve
    server = HTTP::Server.new do |ctx|
      path = ctx.request.path
      known = ["/", "/api/health", "/api/demo", "/api/calculate"].includes?(path)
      case {ctx.request.method, path}
      when {"GET", "/"}
        ctx.response.content_type = "text/html; charset=utf-8"
        ctx.response.print PAGE
      when {"GET", "/api/health"}
        ctx.response.content_type = "application/json"
        ctx.response.print %({"ok":true,"agent":"ara6065","port":#{PORT}})
      when {"GET", "/api/demo"}
        ctx.response.content_type = "application/json"
        ctx.response.print result_json(demo)
      when {"POST", "/api/calculate"}
        begin
          body = JSON.parse(ctx.request.body.not_nil!.gets_to_end)
          inputs = [num(body["a"]), num(body["b"]), num(body["c"]), num(body["d"])]
          values = calculate(inputs[0], inputs[1], inputs[2], inputs[3],
            (body["variant"]?.try(&.as_i) || 1))
          ctx.response.content_type = "application/json"
          ctx.response.print result_json(values, inputs)
        rescue ex
          ctx.response.status_code = 400
          ctx.response.content_type = "application/json"
          ctx.response.print({"error" => ex.message}.to_json)
        end
      else
        ctx.response.content_type = "application/json"
        if known
          ctx.response.status_code = 405
          ctx.response.print %({"error":"method not allowed"})
        else
          ctx.response.status_code = 404
          ctx.response.print %({"error":"not found"})
        end
      end
    end
    puts "ARA 6065 #{NAME_EN} at http://127.0.0.1:#{PORT}"
    server.bind_tcp "127.0.0.1", PORT
    server.listen
  end

  def self.main(args : Array(String))
    lang = "en"
    args = args.reject do |arg|
      if arg.starts_with?("--lang=")
        lang = arg.split("=", 2)[1]
        true
      else
        false
      end
    end
    case args[0]?
    when "demo", nil
      name = {"pt" => NAME_PT, "es" => NAME_ES}.fetch(lang, NAME_EN)
      puts name
      puts result_json(demo)
    when "calculate"
      nums = args[1, 4].map(&.to_f)
      variant = args[5]?.try(&.to_i) || 1
      puts result_json(calculate(nums[0], nums[1], nums[2], nums[3], variant), nums)
    when "grafico"
      path = args[1]? || "assets/grafico.svg"
      File.write(path, grafico_svg)
      puts "wrote #{path}"
    when "serve"
      serve
    when "--version", "version"
      puts "ara6065 #{VERSION}"
    else
      puts "usage: ara6065 [demo|calculate A B C D [VARIANT]|grafico [PATH]|serve|--version] [--lang=en|pt|es]"
    end
  end
end
