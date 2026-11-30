-- ZeDUI/tools/qa/gallery_v2_newsave.lua  (Nov 29 2026, QA; tag ngs): a NEW world for the 1.0 gallery. The director,
-- Nov 29: "Just reset the whole scene. The scene is tired. It's been used for so many QA tests. This is not a photo
-- scene. It's like the middle of winter ... New character, new world, no crap on the ground."
-- At the main menu (pushed by zedqa_menu_mods_run.ps1 with ZeD alone on): vanilla's debug-scenario path (as
-- zedqa_new_shot_save.lua), Sandbox, the game's own default start (July 9 1993, summer), zombies thin but there
-- (population 0.2 of normal, no respawn), a new Angel Cross (male) standing by the West Point Fossoil, save folder
-- Saves/Sandbox/ZeD-Shots-Gallery. Nothing of the old ZeD-QA save is used. The story stage dresses him and gives him his
-- job, traits and skills (gallery_story_stage.lua). The runner times out while the world loads and quits the game
-- from in game, which saves the new world. grep "ZEDQA ngs".
local function say(s) print("ZEDQA ngs " .. tostring(s)) end
local SAVE = "ZeD-Shots-Gallery"
if getPlayer() then say("in game already: nothing to do"); say("DONE"); return end
local opts = getSandboxOptions()
local ms = MainScreen and MainScreen.instance
if not ms then say("ERR no MainScreen"); say("DONE"); return end
local desc = ms.desc
if not desc then
    desc = SurvivorFactory.CreateSurvivor(SurvivorType.Neutral, false)
    ms.desc = desc
end
desc:setFemale(false)
desc:setForename("Jon")   -- (Nov 29 2026, the director: "Angel Cross was the beta player ... Jon Zomboid is the new character")
desc:setSurname("Zomboid")
local function setOpt(name, v) pcall(function() local o = opts:getOptionByName(name); if o then o:setValue(v) end end) end
debugScenarios = debugScenarios or {}
debugScenarios.ZeDGallery = {
    name = "ZeD gallery",
    startLoc = { x = 12064, y = 7131, z = 0 },   -- by the West Point Fossoil (rooms 12052-12069 x 7117-7126)
    setSandbox = function()
        SandboxVars.ZombieConfig = SandboxVars.ZombieConfig or {}
        SandboxVars.ZombieConfig.PopulationMultiplier = 0.2
        SandboxVars.ZombieConfig.PopulationStartMultiplier = 0.2
        SandboxVars.ZombieConfig.PopulationPeakMultiplier = 0.2
        SandboxVars.ZombieConfig.RespawnHours = 0.0
        SandboxVars.VehicleEasyUse = true
        setOpt("ZombieConfig.PopulationMultiplier", 0.2)
        setOpt("ZombieConfig.PopulationStartMultiplier", 0.2)
        setOpt("ZombieConfig.PopulationPeakMultiplier", 0.2)
        setOpt("ZombieConfig.RespawnHours", 0.0)
        setOpt("VehicleEasyUse", true)
        pcall(function() opts:toLua() end)
    end,
    onStart = function() end,
}
selectedDebugScenario = debugScenarios.ZeDGallery
selectedDebugScenario.setSandbox()
ZeD = ZeD or {}
ZeD.QAAutoload = true   -- (ZeD setup's first-run page stays shut)
getWorld():setGameMode("Sandbox")
getWorld():setMap("Muldraugh, KY")
createWorld(SAVE)
GameWindow.doRenderEvent(false)
Events.OnNewGame.Add(DebugScenarios.ongamestart)
forceChangeState(LoadingQueueState.new())
say("launched " .. SAVE .. " (Jon Zomboid, male, by the West Point Fossoil, July 9 1993, zombies 0.2)")
