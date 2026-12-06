import { chromium } from "playwright";
import assert from "node:assert/strict";
const browser = await chromium.launch({headless: true});
try {
  const page = await browser.newPage({viewport:{width:1280,height:1000}});
  page.on("pageerror",error => console.error("Browser error:", error.message));
  page.on("console",message => {
    if(message.type()==="error") console.error("Browser console:",message.text());
  });
  await page.goto("http://127.0.0.1:8765/",{waitUntil:"domcontentloaded"});
  await page.locator("#type").waitFor({timeout:180000});
  async function verify(type,id,count=null) {
    await page.locator("#type").selectOption(type);
    if(count!==null) {
      await page.locator("#count").selectOption(String(count));
    } else {
      await page.waitForFunction(()=>!document.querySelector("#count"));
    }
    await page.waitForFunction(id=>Array.from(document.querySelectorAll("#palette option")).some(o=>o.value===id),id,{timeout:60000});
    await page.locator("#palette").selectOption(id);
    await page.waitForFunction(({type,id})=>{
      const img=document.querySelector("#gallery img");
      const strip=document.querySelector("#swatches img");
      const path="figures/"+type+"/"+id;
      return img?.complete&&img.naturalWidth>0&&img.getAttribute("src")===path+".svg"&&
        strip?.complete&&strip.naturalWidth>0&&strip.getAttribute("src")===path+"-swatches.svg"&&
        document.querySelector("#r_code")?.textContent.includes("scale_colour_");
    },{type,id},{timeout:60000});
    assert.equal(await page.locator("#vision").count(),0);
    assert.equal(await page.locator("input[type=file]").count(),0);
    assert.equal(await page.locator("#codes_hex").count(),1);
    assert.equal(await page.locator("#codes_rgb").count(),1);
    assert.equal(await page.locator("#codes_hsl").count(),1);
  }
  await verify("categorical","3",3);
  await verify("categorical","4",4);
  await page.screenshot({path:"build/browser-desktop.png",fullPage:true});
  await verify("categorical","5",5);
  await verify("sequential","sequential");
  await verify("diverging","diverging");
  await verify("binary","binary");
  await page.setViewportSize({width:390,height:844});
  await page.screenshot({path:"build/browser-mobile.png",fullPage:true});
  console.log("All six demo selections and pre-rendered assets verified in Chromium.");
} finally {
  await browser.close();
}
