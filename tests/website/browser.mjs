import { chromium } from "playwright";
import assert from "node:assert/strict";

const url = process.env.PERU_BROWSER_URL || "http://127.0.0.1:8765/";
const browser = await chromium.launch({headless: true});
let page;
const errors = [];
try {
  const context = await browser.newContext({viewport:{width:1280,height:1000}});
  page = await context.newPage();
  page.on("pageerror",error => { console.error("Browser error:", error.message); errors.push("pageerror: " + error.message); });
  page.on("console",message => {
    if(message.type()==="error") { console.error("Browser error:",message.text()); errors.push("console: " + message.text()); }
    else if(message.type()==="warning") console.error("Browser warning:",message.text());
  });
  page.on("requestfailed",request => {
    const reason = request.failure()?.errorText || "";
    console.error("Request failed:",request.url(),reason);
    // Shinylive triggers a service-worker startup reload that can abort the first fetch.
    if (reason !== "net::ERR_ABORTED") {
      errors.push("requestfailed: " + request.url() + " (" + reason + ")");
    }
  });
  page.on("response",response => {
    if(response.status()>=400) { console.error("HTTP",response.status(),response.url()); errors.push("http " + response.status() + ": " + response.url()); }
  });

  await page.goto(url,{waitUntil:"domcontentloaded"});
  await page.locator("#cards button.card").first().waitFor();
  assert.equal(await page.locator("#cards button.card").count(),41);
  const galleryPhotos = page.locator("#cards .card img");
  assert.equal(await galleryPhotos.count(),41);
  await galleryPhotos.evaluateAll(images => Promise.all(images.map(img => {
    img.loading = "eager";
    return img.decode();
  })));
  assert.equal(await page.locator("#cards .source").filter({hasText:"Preview only"}).count(),0);
  await page.locator("#studioLink").click();
  await page.locator("#figure[src]").waitFor({state:"visible"});
  await page.locator("#figure").evaluate(img => img.decode());
  assert.equal(await page.locator("#colors button").count(),3);
  assert.match(await page.locator("#example").innerText(),/scale_fill_peru\("mantos-paracas"\)/);
  assert.equal(await page.locator("#workspace [download]").count(),0);
  assert.match(await page.locator("#cite").textContent(),/citation\("perucolors"\)/);
  await page.locator("#panel").selectOption("0");
  const optionValues = selector => page.locator(selector+" option").evaluateAll(options=>options.map(o=>o.value));
  const secondPalettes = () => optionValues("#other");
  assert.deepEqual(await secondPalettes(),(await optionValues("#choice")).filter(id=>id!=="mantos-paracas"));
  assert.ok((await secondPalettes()).length>0);
  await page.locator("#pair img").last().evaluate(img => img.decode());
  await page.locator("#size").selectOption("13");
  assert.equal(await page.locator("#choice").inputValue(),"collpa-de-tambopata");
  assert.ok(await page.locator("#panel").isDisabled());
  assert.deepEqual(await secondPalettes(),[]);
  assert.match(await page.locator("#comparison-status:visible").innerText(),/No other categorical palette has 13 colors/);
  assert.equal(await page.locator("#pair img").count(),0);
  assert.ok(await page.locator("#other").isHidden());
  await page.locator("#figure:visible").evaluate(img => img.decode());
  await page.locator("#type").selectOption("sequential");
  assert.ok(await page.locator("#panel").isEnabled());
  assert.ok(await page.locator("#comparison-status").isHidden());
  const sequential = await page.locator("#choice").inputValue();
  assert.deepEqual(await secondPalettes(),(await optionValues("#choice")).filter(id=>id!==sequential));
  await page.locator("#panel").selectOption("0");
  await page.locator("#pair img").last().evaluate(img => img.decode());
  const script = await page.locator('script[src$="/site.js"]').evaluate(el=>el.src);
  await page.goto(new URL(".",script).href,{waitUntil:"domcontentloaded"});
  // Shinylive runs its Shiny UI inside iframe.app-frame, not the outer shell.
  // FrameLocator follows the iframe across the service-worker startup reload.
  const app = page.frameLocator("#root iframe.app-frame");
  await app.locator("#type").waitFor({state:"visible",timeout:180000});
  const revision=(process.env.PERU_EXPECTED_REVISION||process.env.GITHUB_SHA||"local").slice(0,12);
  assert.ok(new URL(page.url()).pathname.endsWith("/v-"+revision+"/"),
    "Explorer must use the current versioned release");
  assert.equal((await app.locator("#site_revision").innerText()).trim(),revision,
    "The running app must be from this deployment");
  const handle = await page.locator("#root iframe.app-frame").elementHandle();
  const frame = await handle.contentFrame();
  assert.ok(frame,"Shinylive viewer frame is unavailable");
  console.log("Shiny UI ready inside the viewer iframe:",frame.url());

  async function verify(type,id,count=null) {
    await app.locator("#type").selectOption(type);
    if(count!==null) {
      await app.locator("#count").waitFor({state:"visible",timeout:60000});
      await app.locator("#count").selectOption(String(count),{timeout:60000});
    } else {
      await app.locator("#count").waitFor({state:"detached",timeout:60000});
    }
    // Wait for the dependent selector to contain the desired palette.
    await frame.waitForFunction(id=>Array.from(document.querySelectorAll("#palette option")).some(o=>o.value===id),id,{timeout:60000});
    await app.locator("#palette").selectOption(id);
    // All outputs are reactive; wait for the requested assets and matching
    // scale/code fields, rather than assuming the DOM updates synchronously.
    await frame.waitForFunction(({type,id,count})=>{
      const img=document.querySelector("#gallery img");
      const strip=document.querySelector("#swatches img");
      const path="figures/"+type+"/"+id;
      const code=document.querySelector("#r_code")?.textContent||"";
      const hex=(document.querySelector("#codes_hex")?.textContent||"").trim().split(/\s+/);
      const rgb=document.querySelector("#codes_rgb")?.textContent||"";
      const hsl=document.querySelector("#codes_hsl")?.textContent||"";
      return document.querySelector("#type")?.value===type&&
        document.querySelector("#palette")?.value===id&&
        (count===null||document.querySelector("#count")?.value===String(count))&&
        img?.complete&&img.naturalWidth>0&&img.getAttribute("src")?.endsWith(path+".svg")&&
        strip?.complete&&strip.naturalWidth>0&&strip.getAttribute("src")?.endsWith(path+"-swatches.svg")&&
        code.includes('scale_color_peru("'+id+'")')&&
        code.includes('scale_fill_peru("'+id+'")')&&
        hex.length>=2&&hex.every(c=>/^#[0-9A-F]{6}$/i.test(c))&&
        (count===null||hex.length===count)&&
        rgb.includes("rgb(")&&hsl.includes("hsl(");
    },{type,id,count},{timeout:60000});
    assert.equal(await app.locator("#vision").count(),0);
    assert.equal(await app.locator("#palette_header a").count(),0,"No palette-source links");
    assert.ok((await app.locator("#palette_description").innerText()).trim().length>0,"Description retained");
    assert.match(await app.locator("body").evaluate(el=>getComputedStyle(el).fontFamily),/Arial/);
    assert.equal(await app.locator("input[type=file]").count(),0);
    console.log("Verified",type,id);
  }

  const released = [
    ["categorical","mantos-paracas",3],
    ["categorical","textil-de-chinchero",4],
    ["categorical","vinicunca-estratos",4],
    ["categorical","arte-chicha",8],
    ["categorical","polleras",5],
    ["categorical","shipibo-konibo",5],
    ["categorical","achiote",3],
    ["categorical","puya-raimondii",3],
    ["categorical","tumbo",4],
    ["categorical","tarwi",6],
    ["categorical","ukumari",3],
    ["categorical","pinguino-de-humboldt",4],
    ["categorical","rana-fantastica",4],
    ["categorical","tucan-de-garganta-blanca",6],
    ["categorical","aguaje-de-loreto",5],
    ["categorical","mar-de-paracas",6],
    ["categorical","quinua-de-apurimac",4],
    ["categorical","mariposas-de-manu",3],
    ["categorical","mascaras-de-paucartambo",5],
    ["categorical","atardecer-en-huacachina",7],
    ["categorical","fiesta-de-la-candelaria",9],
    ["categorical","andenes-de-moray",3],
    ["categorical","mascara-saqra",10],
    ["categorical","pedreria-de-la-diablada",12],
    ["categorical","collpa-de-tambopata",13],
    ["sequential","chinancocha",null],
    ["sequential","orconcocha",null],
    ["sequential","camu-camu",null],
    ["sequential","lucuma",null],
    ["sequential","queuna",null],
    ["sequential","papa-morada",null],
    ["diverging","guacamayo-escarlata",null],
    ["diverging","colibri-maravilloso",null],
    ["diverging","zorro-de-sechura",null],
    ["diverging","vinicunca-divergente",null],
    ["binary","gallito-de-las-rocas",null],
    ["binary","cantuta",null],
    ["binary","pava-aliblanca",null],
    ["binary","amancaes",null],
    ["binary","guacamayo-azul",null],
    ["binary","playa-roja",null]
  ];
  assert.equal(released.length,41);
  assert.match(await app.locator("#catalog_notice").innerText(),/41 palettes/);
  for(const [type,id,count] of released) {
    await verify(type,id,count);
    if(id==="polleras")
      await page.screenshot({path:"build/browser-desktop.png",fullPage:true});
    if(["polleras","chinancocha","vinicunca-divergente","playa-roja"].includes(id))
      // Shiny can replace the verified image while Playwright waits for layout.
      await app.locator("#gallery").screenshot({path:"build/gallery-"+type+".png"});
  }
  await verify("categorical","mantos-paracas",3);
  // Smoke-check copy button (including rapid double-click) and download link.
  const copyBtn = app.locator('[data-copy-target="r_code"]');
  const origLabel = (await copyBtn.innerText()).trim();
  await copyBtn.click();
  await copyBtn.click();
  await page.waitForTimeout(1800);
  assert.equal((await copyBtn.innerText()).trim(), origLabel, "Copy button label must reset after double-click");
  const dlHref = await app.locator(".download-link").getAttribute("href");
  assert.ok(dlHref && dlHref.endsWith("figures/categorical/mantos-paracas.svg"), "Download link must resolve to SVG");
  assert.equal(errors.length, 0, "Unexpected browser/network errors: " + errors.join(" | "));
  console.log("All 41 package palettes verified in Chromium.");
  await page.setViewportSize({width:390,height:844});
  await page.screenshot({path:"build/browser-mobile.png",fullPage:true});
} catch(error) {
  // Preserve startup errors and the actual iframe contents for diagnosis.
  if(page) {
    await page.screenshot({path:"build/browser-failure.png",fullPage:true,timeout:10000}).catch(()=>{});
    for(const frame of page.frames()) {
      const body=await frame.locator("body").innerText({timeout:3000}).catch(()=>"<unavailable>");
      console.error("Frame:",frame.url(),"\n",body.slice(0,4000));
    }
  }
  throw error;
} finally {
  await browser.close();
}
