const fs = require("node:fs");
const vm = require("node:vm");
const assert = require("node:assert/strict");
const engine = fs.readFileSync("toolkit/components/enterprisepolicies/EnterprisePoliciesParent.sys.mjs","utf8");
assert.ok(!engine.includes("filterLibertyRegistry"));
assert.ok(engine.includes("new WindowsGPOPoliciesProvider()"));
assert.ok(engine.includes("new JSONPoliciesProvider()"));
assert.ok(fs.readFileSync("browser/app/module.ver","latin1").includes("WIN32_MODULE_PRODUCTNAME=Liberty Fox"));
const js = fs.readFileSync("browser/base/content/utilityOverlay.js","utf8");
function tab(value, priv=false, enabled=true, overridden=false) {
  const context = {URL,window:{},Services:{prefs:{getBoolPref:(key,d)=>key=="browser.newtabpage.enabled"?enabled:d,getStringPref:()=>value}},PrivateBrowsingUtils:{isWindowPrivate:()=>priv},AboutNewTab:{newTabURL:"fallback",newTabURLOverridden:overridden},AIWindow:{isAIWindowActive:()=>false}};
  vm.runInNewContext(js.slice(js.indexOf('Object.defineProperty(this, "BROWSER_NEW_TAB_URL"'),js.indexOf("var TAB_DROP_TYPE")),context);
  return context.BROWSER_NEW_TAB_URL;
}
assert.equal(tab(" https://example.org "),"https://example.org/");
assert.equal(tab("http://localhost:3000"),"http://localhost:3000/");
for(const v of ["javascript:alert(1)","file:///x","data:text/html,x","https://a:b@test","bad",""]) assert.equal(tab(v),"fallback");
assert.equal(tab("https://example.org",true),"about:privatebrowsing");
assert.equal(tab("https://example.org",false,false),"fallback");
assert.equal(tab("https://example.org",false,true,true),"fallback");
console.log("Policy provider checks and tab tests passed");
