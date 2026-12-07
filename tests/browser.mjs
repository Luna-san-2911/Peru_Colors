import { chromium } from "playwright";
import assert from "node:assert/strict";

const url = process.env.PERU_BROWSER_URL || "http://127.0.0.1:8765/";
const browser = await chromium.launch({headless: true});
let page;
try {
  const context = await browser.newContext({viewport:{width:1280,height:1000}});
  page = await context.newPage();
  page.on("pageerror",error => console.error("Browser error:", error.message));
  page.on("console",message => {
    if(["error","warning"].includes(message.type()))
      console.error("Browser",message.type()+":",message.text());
  });
  page.on("requestfailed",request =>
    console.error("Request failed:",request.url(),request.failure()?.errorText));
  page.on("response",response => {
    if(response.status()>=400) console.error("HTTP",response.status(),response.url());
  });

  await page.goto(url,{waitUntil:"domcontentloaded"});
  // Shinylive runs its Shiny UI inside iframe.app-frame, not the outer shell.
  // FrameLocator follows the iframe across the service-worker startup reload.
  const app = page.frameLocator("#root iframe.app-frame");
  await app.locator("#type").waitFor({state:"visible",timeout:180000});
  const revision=(process.env.GITHUB_SHA||"local").slice(0,12);
  assert.ok(new URL(page.url()).pathname.endsWith("/v-"+revision+"/"),
    "Root must open the current versioned release");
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
      const discrete=type==="categorical"||type==="binary";
      return document.querySelector("#type")?.value===type&&
        document.querySelector("#palette")?.value===id&&
        (count===null||document.querySelector("#count")?.value===String(count))&&
        img?.complete&&img.naturalWidth>0&&img.getAttribute("src")?.endsWith(path+".svg")&&
        strip?.complete&&strip.naturalWidth>0&&strip.getAttribute("src")?.endsWith(path+"-swatches.svg")&&
        code.includes(discrete?"scale_colour_manual":"scale_colour_gradientn")&&
        hex.length>=2&&hex.every(c=>/^#[0-9A-F]{6}$/i.test(c)&&code.toUpperCase().includes(c.toUpperCase()))&&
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

  if(process.env.PERU_CATALOG==="preview") {
    const draft = [
      ["categorical","mantos-paracas",3],
      ["categorical","textil-de-chinchero",4],
      ["categorical","vinicunca-estratos",4],
      ["categorical","retablo-ayacuchano",4],
      ["categorical","arte-chicha",5],
      ["categorical","polleras",5],
      ["categorical","shipibo-konibo",5],
      ["sequential","chinancocha",null],
      ["sequential","orconcocha",null],
      ["sequential","maiz-morado",null],
      ["sequential","papa-morada",null],
      ["diverging","vinicunca-divergente",null],
      ["diverging","amazonia",null],
      ["binary","gallito-de-las-rocas",null],
      ["binary","helena",null],
      ["binary","cantuta",null],
      ["binary","playa-roja",null]
    ];
    assert.equal(draft.length,17);
    assert.equal(await app.locator("#curation_notice").count(),1);
    assert.equal(await app.locator(".status").count(),0);
    for(const [type,id,count] of draft) {
      await verify(type,id,count);
      if(id==="polleras") {
        await page.screenshot({path:"build/browser-desktop.png",fullPage:true});
      }
      if(["polleras","chinancocha","amazonia","helena"].includes(id))
        await app.locator("#gallery img").screenshot({path:"build/gallery-"+type+".png"});
    }
    // Switching back to categorical must reconstruct the count selector.
    await verify("categorical","mantos-paracas",3);
    console.log("All 17 unapproved curation palettes verified in Chromium.");
  } else {
    await verify("categorical","3",3);
    await verify("categorical","4",4);
    await page.screenshot({path:"build/browser-desktop.png",fullPage:true});
    await verify("categorical","5",5);
    await verify("sequential","sequential");
    await verify("diverging","diverging");
    await verify("binary","binary");
    await verify("categorical","3",3);
    console.log("All six development fixtures verified in Chromium.");
  }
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
