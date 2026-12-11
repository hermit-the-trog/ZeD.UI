"""Collections survey, step 5: a static scan of each Workshop mod's Lua for interface that ZeD hides or replaces.

  python scan.py <content_dir> <ids.txt> <out.json>
      content_dir  C:/steamcmd/steamapps/workshop/content/108600 (one folder per Workshop id)
      ids.txt      Workshop ids, one per line
      out.json     per Workshop id: its mods (id, name, requires, Java), the signals found, a draft class

What it reads: for every mod folder in the item (mods/<folder>), the Build 42 roots (42, 42.x, common) and their
media/lua (client, shared, server). Comments are dropped before matching.

What it looks for (SURFACES below; each is a vanilla screen ZeD hides, parks off-screen or replaces with its own):
  a hook       Class.fn = ..., function Class:fn(...), Class["fn"] = ..., also through a local alias of the class
  a takeover   Class = ... (the global replaced)
  a page       addView on the Character window (getPlayerInfoPanel / ISCharacterInfoWindow)
  a row        item tooltip lines: ISToolTipInv hooks, DoTooltip patched through __classmetatables, Starlit's
               onFillItemTooltip
  an exercise  FitnessExercises.exercisesType.X = ...
  a moodle     Moodle Framework moodles (MF.createMoodle, MF.ISMoodle), MoodlesUI, ISMoodle
A derive (MyWindow = ISHealthPanel:derive(...)) is the mod's own window built from vanilla parts: it passes.
What passes through ZeD (counted, not a loss): context-menu events, the mod's own windows, container control
handlers, radial-menu slices, PZAPI mod options, world icons.

Draft classes: java, not_b42, overhaul, loses, passes, no_ui. They are a draft: the survey's hand checks correct
them (OVERRIDES in classify.py).
"""
import json
import os
import re
import sys

# ---------------------------------------------------------------------------------------------------------------------
# the surfaces ZeD hides or replaces: key -> (label, vanilla classes, bridge, methods that only add data and pass)
# ---------------------------------------------------------------------------------------------------------------------
CRAFT = ("ISBaseComponentPanel ISBaseEntityWindow ISBuildPanel ISBuildRecipePanel ISBuildWidgetIngredientsInputs "
         "ISComponentsListPanel ISComponentsTabPanel ISCraftBenchPanel ISCraftInputItemNode ISCraftInputItems "
         "ISCraftInventoryPanel ISCraftLogicPanel ISCraftLogicRecipePanel ISCraftRecipeInfoBox ISCraftRecipePanel "
         "ISCraftRecipeTooltip ISEntityTabWindow ISEntityWindow ISHandCraftPanel ISHandcraftWindow "
         "ISHandcraftWindowHeader ISRecipeScrollingListBox ISTiledIconListBox ISTiledIconPanel ISWidgetAutoToggle "
         "ISWidgetBuildControl ISWidgetCraftControl ISWidgetHandCraftControl ISWidgetIngredients "
         "ISWidgetIngredientsInputs ISWidgetIngredientsOutputs ISWidgetInput ISWidgetOutput ISWidgetRecipeCategories "
         "ISWidgetRecipeFilterPanel ISWidgetRecipeListPanel ISWidgetRecipeSelect ISWidgetRecipeTools "
         "ISWidgetRecipesPanel ISWidgetTitleHeader ISWidgetTooltipInput ISWidgetTooltipOutput ISBuildWindow "
         "ISBuildWindowHeader ISEntityUI ISEntityBuildMenu").split()
MAPS = ("ISWorldMap ISWorldMapButtonPanel ISWorldMapKey ISWorldMapSharing ISWorldMapSymbols ISWorldMapSymbolsTabPanel "
        "ISWorldMapSymbolTool ISWorldMapSymbolTool_AddNote ISWorldMapSymbolTool_AddSymbol WorldMapOptions "
        "AnnotatedMapOverlay ISMiniMap ISMiniMapInner ISMiniMapOuter ISMiniMapTitleBar ISMiniMapOptionsPanel "
        "ISMap ISMapWrapper ISMapSymbolDialog").split()
RADIO = ("ISRadioWindow RWM RWMChannel RWMChannelTV RWMElement RWMGeneral RWMGridPower RWMMedia RWMMicrophone "
         "RWMPanel RWMPower RWMSignal RWMVolume").split()
INFO = ("ISGeneratorInfoWindow ISFarmingInfo ISFarmingWindow ISCampingInfoWindow ISBBQInfoWindow "
        "ISFireplaceInfoWindow ISOvenUI ISMicrowaveUI ISFluidInfoUI ISFluidTransferUI ISFluidContainerPanel "
        "ISAnimalUI ISAnimalAvatar ISHutchUI ISFeedingTroughUI ISTradingUI ISPostDeathUI ISGarmentUI "
        "ISVehicleSeatUI ISVehicleACUI ISLightbarUI ISButcherHookUI ISAnimalZoneFirstInfo "
        "ISDesignationZonePanel ISSleepingUI ISMoveableInfoWindow").split()
MENU = ("MainScreen ModSelector ModInfoPanel ModListPresets LoadGameScreen NewGameScreen MapSpawnSelect "
        "CharacterCreationMain CharacterCreationProfession CharacterCreationAvatar CharacterCreationHeader "
        "SandboxOptionsScreen WorldSelect ISModsNagPanel ServerSettingsScreen ConnectToServer MultiplayerUI "
        "ISScoreboard").split()

# a hook counts only on a function the game itself has: one the class defines in the game's Lua (read at start from
# the game folder) or one every panel inherits (UI_BASE). A new function a mod puts on the class is called from
# somewhere else, which is the real hook. Then per surface:
#   pass   functions ZeD still runs as the game's own (it calls them, or its menus are the game's): hooks there pass
#   only   when given, only these count (the screen is the game's engine, ZeD reads it; drawing hooks are what is lost)
#   calls  True: the game's menu callbacks (on..., not mouse / pad / key events) pass, as ZeD builds the menu with
#          the game's own builder
UI_BASE = {"render", "prerender", "onMouseDown", "onMouseUp", "onRightMouseDown", "onRightMouseUp", "onMouseMove",
           "onMouseMoveOutside", "onMouseWheel", "onMouseDoubleClick", "onMouseUpOutside", "createChildren",
           "initialise", "instantiate", "new", "update", "setVisible", "close", "onJoypadDown", "onJoypadDirUp",
           "onJoypadDirDown", "onJoypadDirLeft", "onJoypadDirRight", "onGainJoypadFocus", "onLoseJoypadFocus",
           "addToUIManager", "removeFromUIManager", "onResize", "bringToTop", "onKeyPress", "onKeyRelease"}
UI_EVENTS = {m for m in UI_BASE if m.startswith("on")} | {"onClick", "onTabTornOff", "onOptionMouseDown",
                                                          "onListRightMouseUp", "onListMouseDown", "onListMouseUp",
                                                          "onBackpackMouseDown", "onBackpackRightMouseDown",
                                                          "onBackpackClick"}
DRAW = {"render", "prerender", "new", "instantiate", "createChildren", "create", "initialise", "onResolutionChange",
        "drawRect", "drawText", "calcHeight", "setFontFromOption", "onMouseMove", "addPage", "addTab"}

S = {}


def surf(key, label, classes, bridge=None, passes=(), only=None, calls=False):
    S[key] = {"label": label, "classes": classes, "bridge": bridge, "pass": set(passes),
              "only": set(only) if only else None, "calls": calls}


surf("side_panel", "Side panel (ISEquippedItem)", ["ISEquippedItem"], "side_panel",
     passes={"toggleSafety", "text", "update"})
surf("char_window", "Character window tab (ISCharacterInfoWindow)", ["ISCharacterInfoWindow"], "char_tab",
     passes={"toggleView"})
surf("char_pages", "Character window pages (Info, Skills, Protection, Temperature)",
     ["ISCharacterScreen", "ISCharacterScreenAvatar", "ISCharacterInfo", "ISSkillProgressBar",
      "ISCharacterProtection", "ISClothingInsPanel"], "char_page",
     passes={"hairMenu", "beardMenu", "getPreviousXpLvl"}, calls=True)
surf("health_panel", "Health page (ISHealthPanel)",
     ["ISHealthPanel", "ISHealthBodyPartListBox", "ISHealthBodyPartPanel", "ISNewHealthPanel", "ISBodyPartPanel"],
     "char_page", passes={"doBodyPartContextMenu", "dropItemsOnBodyPart", "IsCharactersInSameCar"}, calls=True)
surf("item_tooltip", "Item tooltip lines (ISToolTipInv / DoTooltip)", ["ISToolTipInv"], "item_rows")
surf("exercises", "Exercise list (FitnessExercises)", ["ISFitnessUI"], "exercises")
surf("moodles", "Moodles placed by the game's column (Moodle Framework, MoodlesUI)", ["MoodlesUI", "ISMoodle"],
     "moodles")
surf("inventory", "Inventory and loot windows (ISInventoryPage / ISInventoryPane)",
     ["ISInventoryPage", "ISInventoryPane", "ISInventoryPageContainerButtonPanel"], "inv_window",
     passes={"lootAll", "transferAll", "getActualItems", "transferItemsByWeight", "canPutIn", "removeAll",
             "GetFloorContainer", "getFloorContainer", "dropItemsInContainer", "isMonitorFloor",
             "doContextualDblClick", "isLiteratureRead", "sortItemsByTypeAndWeight", "OnObjectHighlighted",
             "itemSortByNameInc", "itemSortByNameDesc", "itemSortByWeightAsc", "itemSortByWeightDesc",
             "update"})
surf("hotbar", "Hotbar drawing and clicks (ISHotbar)", ["ISHotbar"],
     only={"render", "prerender", "createChildren", "new", "onRightMouseUp", "onMouseUp", "onMouseDown",
           "onRightMouseDown", "onMouseMove", "setSizeAndPosition", "doMenu"})
surf("crafting", "Crafting and build windows (Entity UI)", CRAFT,
     passes={"CanOpenWindowFor", "FindCraftSurface", "GenericCraftStart", "GetEntityUiConfig", "GetEntityUiStyle",
             "WalkToEntity"})
surf("main_menu", "Main menu and Mods screen", ["MainScreen", "ModSelector", "ModInfoPanel", "ModListPresets",
                                               "ISModsNagPanel", "ModMoreInfo"], "menu_items",
     passes={"onEnterFromGame", "onReturnToGame", "resetLuaIfNeeded", "latestSaveGameMode", "update"})
surf("start_screens", "Start screens drawn by ZeD (new game, traits, looks, sandbox, load)",
     ["LoadGameScreen", "NewGameScreen", "MapSpawnSelect", "CharacterCreationMain", "CharacterCreationProfession",
      "CharacterCreationAvatar", "CharacterCreationHeader", "SandboxOptionsScreen", "WorldSelect",
      "ServerSettingsScreen", "MainOptions", "GameOption", "GameOptions"], None, only=DRAW)
surf("world_map", "World map and mini-map (ISWorldMap / ISMiniMap)", MAPS, "map",
     passes={"IsAllowed", "NeedsLight", "checkKey"})
surf("forage", "Foraging window (ISSearchWindow)", ["ISSearchWindow", "ISZoneDisplay"])
surf("dashboard", "Car dashboard (ISVehicleDashboard)", ["ISVehicleDashboard", "ISVehicleGauge"], "dash")
surf("mechanics", "Mechanics window (ISVehicleMechanics)", ["ISVehicleMechanics"],
     passes={"doPartContextMenu", "doMenuTooltip", "getWrench", "getScrewdriver"}, calls=True)
surf("radio", "Radio window (ISRadioWindow)", RADIO)
surf("info_windows", "Object and info windows", INFO, passes={"doContextMenu", "isCorpseValid", "maxDist"},
     calls=True)
surf("context_draw", "Right-click menu drawing (ISContextMenu)", ["ISContextMenu"],
     only={"render", "prerender", "new", "instantiate", "drawRect", "onMouseMove", "calcHeight",
           "setFontFromOption", "createChildren"})
surf("radial_draw", "Radial menu drawing (ISRadialMenu)", ["ISRadialMenu"],
     only={"render", "prerender", "new", "instantiate", "createChildren"})
SURFACES = S

CLASS2SURF = {}
for k, v in SURFACES.items():
    for c in v["classes"]:
        CLASS2SURF[c] = k

GAME_LUA = r"E:\Project Zomboid\steamapps\common\ProjectZomboid\media\lua"
VANILLA = {}   # class -> set of functions the game defines on it


def load_vanilla(game_lua=GAME_LUA):
    if VANILLA:
        return
    pat = re.compile(r"\bfunction\s+(\w+)\s*[.:]\s*(\w+)\s*\(|^\s*(\w+)\s*[.:]\s*(\w+)\s*=\s*function", re.M)
    for dp, _, fs in os.walk(game_lua):
        for f in fs:
            if not f.endswith(".lua"):
                continue
            t = read(os.path.join(dp, f))
            for m in pat.finditer(t):
                c, fn = (m.group(1), m.group(2)) if m.group(1) else (m.group(3), m.group(4))
                if c in CLASS2SURF:
                    VANILLA.setdefault(c, set()).add(fn)


def counts(cls, fn):
    """does a hook of cls.fn lose something under ZeD?"""
    sv = SURFACES[CLASS2SURF[cls]]
    if fn not in VANILLA.get(cls, set()) and fn not in UI_BASE:
        return False                     # a new function of the mod's own
    if sv["only"] is not None:
        return fn in sv["only"]
    if fn in sv["pass"]:
        return False
    if sv["calls"] and fn.startswith("on") and fn not in UI_EVENTS:
        return False
    return True

PASS_EVENTS = re.compile(r"\b(OnFillWorldObjectContextMenu|OnFillInventoryObjectContextMenu|OnPreFillWorldObjectContextMenu|"
                         r"OnFillInventoryContextMenuNoItems|OnFillSearchIconContextMenu)\b")
PASS_HANDLER = re.compile(r"\b(ISLootWindowObjectControlHandler|ISLootWindowFloorControlHandler|"
                          r"ISInventoryWindowControlHandler)\w*\s*:\s*derive\b|ContainerControls\s*[.:]\s*AddHandler")
PASS_RADIAL = re.compile(r"\b(ISVehicleMenu\.showRadialMenu|ISEmoteRadialMenu|ISFirearmRadialMenu|addSlice)\b")
OWN_WINDOW = re.compile(r"=\s*(ISPanel|ISPanelJoypad|ISCollapsableWindow|ISCollapsableWindowJoypad|ISUIElement|"
                        r"ISRichTextPanel|ISScrollingListBox|ISModalDialog|ISTabPanel|ISButton)\s*:\s*derive\s*\(")
MODOPT = re.compile(r"\bPZAPI\.ModOptions\b|\bModOptions:getInstance\b|\bModOptions\.getInstance\b")
UI_ANY = re.compile(r"\bIS[A-Z]\w*\s*:\s*derive\s*\(|\bgetPlayerInventory\b|\bgetPlayerLoot\b|\bUIManager\b|"
                    r"\bISContextMenu\b|\baddOption\s*\(|\bISToolTip\b|\bHaloTextHelper\b|\bsetHaloNote\b|"
                    r"\bdrawText\w*\s*\(|\bdrawTexture\w*\s*\(|\baddToUIManager\b|\bOnFill\w+ContextMenu\b|"
                    r"\bISRadialMenu\b|\bgetTextManager\b|\bISButton\b")
TOOLTIP_JAVA = re.compile(r"__classmetatables[^\n]{0,200}|\.DoTooltip\s*=(?!=)|\[\s*['\"]DoTooltip['\"]\s*\]\s*=(?!=)")
TOOLTIP_STARLIT = re.compile(r"\bonFillItemTooltip\b|\bInventoryUI\.onFillItemTooltip\b|\bTooltipUI\b")
EXERCISE = re.compile(r"\bFitnessExercises\s*\.\s*exercisesType\s*(\.\s*\w+|\[[^\]]+\])\s*=(?!=)|"
                      r"\btable\.insert\s*\(\s*FitnessExercises")
# Moodle Framework moodles: drawn by the framework at the game column's old place (MF_ISMoodle getXYPosition: the
# right edge, top + offset), which ZeD moves
MF_USE = re.compile(r"\bMF\s*\.\s*(createMoodle|ISMoodle)\b|\brequire\s*\(?\s*['\"]MF/|\bISMoodlesInLuaHandle\b")
# reading the game column's place (not its wiggle): MoodlesUI.getInstance():getX() ...
MOODLES_POS = re.compile(r"\bMoodlesUI\b[^\n]*\b(getX|getY|getAbsoluteX|getAbsoluteY|getWidth|getHeight|setX|setY)\b")
# a mod drawing on or beside the moodles itself: 'moodle' in the file, its own drawing, at the screen's edge
MOODLE_DRAW = re.compile(r"(?is)(?=.*\bmoodle)(?=.*\bdrawTexture\w*\s*\()(?=.*\bgetPlayerScreen(Left|Width|Top)\b)")
CHAR_ADDVIEW = re.compile(r"\baddView\s*\(")
CHAR_PANEL = re.compile(r"\bgetPlayerInfoPanel\b|\bISCharacterInfoWindow\b|\bcharScreen\b|\binfoPanel\b")
SIDE_FIELDS = re.compile(r"\b(searchBtn|mapBtn|invBtn|healthBtn|craftingBtn|buildBtn|movableBtn|zoneBtn|"
                         r"mainHand|offHand|healthIconOscillator)\b")

# the Neat UI / CleanUI family by name: whole vanilla screens redrawn in their own look, the same job as ZeD
OVERHAUL_NAME = re.compile(r"(?i)\bneat\s*_?ui\b|^neat[ _]|\bneat (crafting|building|fitness|map|inventory|"
                           r"equipment|hotbar|vehicle|vanilla|moodles|health)|\bclean\s*_?ui\b|clean ?hot ?bar|"
                           r"\bneatui\w*|\bneat_\w+")
OVERHAUL_LIBS = set()


def strip_comments(src):
    src = re.sub(r"--\[(=*)\[.*?\]\1\]", lambda m: "\n" * m.group(0).count("\n"), src, flags=re.S)
    return re.sub(r"--[^\n]*", "", src)


def read(path):
    try:
        with open(path, "rb") as f:
            b = f.read()
        return b.decode("utf-8", "replace")
    except OSError:
        return ""


def parse_modinfo(path):
    info = {"id": None, "name": None, "require": [], "java": False}
    for line in read(path).splitlines():
        if "=" not in line:
            continue
        k, v = line.split("=", 1)
        k = k.strip().lower()
        v = v.strip()
        if k == "id":
            info["id"] = v.lstrip("\\")
        elif k == "name":
            info["name"] = v
        elif k == "require":
            info["require"] += [x.strip().lstrip("\\") for x in re.split(r"[,;]", v) if x.strip()]
        elif k in ("javajarfile", "javajar", "jar"):
            info["java"] = True
    return info


def b42_roots(moddir):
    roots = []
    for e in sorted(os.listdir(moddir)):
        p = os.path.join(moddir, e)
        if os.path.isdir(p) and (re.match(r"^42(\.\d+)*$", e) or e == "common"):
            roots.append(p)
    return roots


def lua_files(root):
    out = []
    base = os.path.join(root, "media", "lua")
    if not os.path.isdir(base):
        return out
    for dp, _, fs in os.walk(base):
        for f in fs:
            if f.lower().endswith(".lua"):
                out.append(os.path.join(dp, f))
    return out


HOOK_TMPL = (r"(?<![\w.:]){n}\s*[.:]\s*([A-Za-z_]\w*)\s*=(?!=)|"
             r"\bfunction\s+{n}\s*[.:]\s*([A-Za-z_]\w*)\s*\(|"
             r"(?<![\w.:]){n}\s*\[\s*['\"](\w+)['\"]\s*\]\s*=(?!=)|"
             # a class nested in a vanilla one (ModSelector.ModLoadOrderPanel): only the panel functions count
             r"\bfunction\s+{n}\s*\.\s*[A-Z]\w*\s*[.:]\s*([A-Za-z_]\w*)\s*\(|"
             r"(?<![\w.:]){n}\s*\.\s*[A-Z]\w*\s*[.:]\s*([A-Za-z_]\w*)\s*=(?!=)")


def scan_file(path, text):
    """signals: list of (surface, kind, detail, line)"""
    sig = []
    lines = text.split("\n")

    def line_of(pos):
        return text.count("\n", 0, pos) + 1

    # local aliases of vanilla classes: local X = ISEquippedItem
    alias = {}
    nested = set()
    for m in re.finditer(r"\blocal\s+(\w+)\s*=\s*(\w+)(\s*\.\s*[A-Z]\w*)?\s*(?:$|;|\n)", text, flags=re.M):
        if m.group(2) in CLASS2SURF and m.group(1) != m.group(2):
            alias[m.group(1)] = m.group(2)
            if m.group(3):
                nested.add(m.group(1))   # an alias of a nested class: only the panel functions count
    names = dict((c, c) for c in CLASS2SURF)
    names.update(alias)
    present = [n for n in names if re.search(r"\b" + re.escape(n) + r"\b", text)]
    for n in present:
        cls = names[n]
        surf = CLASS2SURF[cls]
        pat = re.compile(HOOK_TMPL.format(n=re.escape(n)))
        for m in pat.finditer(text):
            fn = m.group(1) or m.group(2) or m.group(3)
            inner = m.group(4) or m.group(5)
            # (a derived class's own methods are not hooks: MyWin = ISHealthPanel:derive -> function MyWin:render
            # names MyWin, never the vanilla class)
            if inner or n in nested:
                fn = inner or fn
                if fn not in UI_BASE:
                    continue
            elif not counts(cls, fn):
                continue
            sig.append((surf, "hook", cls + "." + fn, line_of(m.start())))
        # the global itself replaced (not a stub for a missing class: X = {} / X = nil / X = X or ...)
        if n == cls:
            for m in re.finditer(r"(?:^|\n)[ \t]*" + re.escape(n) + r"\s*=(?!=)\s*([^\n]*)", text):
                rhs = m.group(1).strip()
                # (a stub, a table field in a list of names: ISHotbar = true, ...)
                if re.match(re.escape(n) + r"\s+or\b", rhs) or re.match(r"(\{|nil|true|false|\d|['\"])", rhs) \
                        or rhs.rstrip().endswith(","):
                    continue
                sig.append((surf, "takeover", cls + " = " + rhs[:60], line_of(m.start())))
    m = MOODLES_POS.search(text)
    if m:
        sig.append(("moodles", "moodles_ui", m.group(0)[:50], line_of(m.start())))
    elif MOODLE_DRAW.match(text) and not MF_USE.search(text):
        m = re.search(r"\bgetPlayerScreen(Left|Width|Top)\b", text)
        sig.append(("moodles", "moodle_draw", "draws by the moodles", line_of(m.start())))
    if CHAR_ADDVIEW.search(text) and CHAR_PANEL.search(text):
        m = CHAR_ADDVIEW.search(text)
        sig.append(("char_window", "addView", "addView", line_of(m.start())))
    for m in TOOLTIP_JAVA.finditer(text):
        s = m.group(0)
        if "DoTooltip" in s or "DoTooltip" in text[m.start():m.start() + 600]:
            sig.append(("item_tooltip", "java_tooltip", s.strip()[:60], line_of(m.start())))
            break
    for m in TOOLTIP_STARLIT.finditer(text):
        sig.append(("item_tooltip", "starlit_tooltip", m.group(0), line_of(m.start())))
        break
    for m in EXERCISE.finditer(text):
        sig.append(("exercises", "exercise", m.group(0)[:60], line_of(m.start())))
    for m in MF_USE.finditer(text):
        sig.append(("moodles", "moodle_framework", m.group(0)[:40], line_of(m.start())))
        break
    side = [s for s in sig if s[0] == "side_panel"]
    if side:
        m = SIDE_FIELDS.search(text)
        if m:
            sig.append(("side_panel", "vanilla_button", m.group(0), line_of(m.start())))
        elif re.search(r"\baddChild\s*\(|\bISButton\s*:\s*new\b", text):
            # only a button of its own added to the column: ZeD keeps the column up for it (Overrides/Belt.lua)
            sig = [s for s in sig if s[0] != "side_panel"] + [("pass_side_button", "hook", side[0][2], side[0][3])]
    return sig


def scan_item(content, wid):
    root = os.path.join(content, wid)
    res = {"id": wid, "present": os.path.isdir(root), "mods": [], "signals": [], "pass": [], "lua_files": 0,
           "lua_lines": 0, "surf_lines": {}, "has_jar": False, "b42": False, "ui_any": False}
    if not res["present"]:
        return res
    mods_dir = os.path.join(root, "mods")
    folders = []
    if os.path.isdir(mods_dir):
        folders = [os.path.join(mods_dir, d) for d in sorted(os.listdir(mods_dir))
                   if os.path.isdir(os.path.join(mods_dir, d))]
    for dp, _, fs in os.walk(root):
        if any(f.lower().endswith(".jar") for f in fs):
            res["has_jar"] = True
            break
    for md in folders:
        roots = b42_roots(md)
        mi_path = None
        for r in roots[::-1] + [md]:
            if os.path.isfile(os.path.join(r, "mod.info")):
                mi_path = os.path.join(r, "mod.info")
                break
        info = parse_modinfo(mi_path) if mi_path else {"id": None, "name": None, "require": [], "java": False}
        info["folder"] = os.path.basename(md)
        info["b42"] = bool(roots)
        res["mods"].append(info)
        if roots:
            res["b42"] = True
        seen = set()
        for r in roots:
            for f in lua_files(r):
                rel = os.path.relpath(f, md).replace("\\", "/")
                # a 42.x folder overrides the same file in 42 / common: keep each relative path under media once
                key = rel.split("/media/", 1)[-1]
                if key in seen:
                    continue
                seen.add(key)
                text = strip_comments(read(f))
                n = text.count("\n") + 1
                res["lua_files"] += 1
                res["lua_lines"] += n
                if UI_ANY.search(text):
                    res["ui_any"] = True
                sig = scan_file(f, text)
                for s in sig:
                    if s[0].startswith("pass_"):
                        res["pass"].append([s[0][5:], rel])
                    else:
                        res["signals"].append([s[0], s[1], s[2], rel, s[3]])
                sig = [s for s in sig if not s[0].startswith("pass_")]
                for surf in set(s[0] for s in sig):
                    res["surf_lines"][surf] = res["surf_lines"].get(surf, 0) + n
                if PASS_EVENTS.search(text):
                    res["pass"].append(["context_menu", rel])
                if PASS_HANDLER.search(text):
                    res["pass"].append(["container_handler", rel])
                if PASS_RADIAL.search(text):
                    res["pass"].append(["radial_slices", rel])
                if OWN_WINDOW.search(text):
                    res["pass"].append(["own_window", rel])
                if MODOPT.search(text):
                    res["pass"].append(["mod_options", rel])
    return res


def draft_class(r):
    mods = r["mods"]
    ids = set(m["id"] for m in mods if m["id"])
    reqs = set(x for m in mods for x in m["require"])
    names = " ".join((m["name"] or "") + " " + (m["id"] or "") for m in mods)
    if not r["present"]:
        return "not_testable", "not downloaded"
    if not mods:
        return "not_testable", "no mods folder"
    if "ZombieBuddy" in ids or "ZombieBuddy" in reqs or any(m["java"] for m in mods) or r["has_jar"]:
        return "java", "Java (ZombieBuddy or a jar)"
    if not r["b42"]:
        return "not_b42", "no 42 or common folder (Build 41 only)"
    surfs = sorted(set(s[0] for s in r["signals"]))
    if (OVERHAUL_NAME.search(names) or (reqs & OVERHAUL_LIBS)) and surfs:
        return "overhaul", ", ".join(surfs)
    if surfs:
        return "loses", ", ".join(surfs)
    if r["pass"] or r["ui_any"]:
        return "passes", ", ".join(sorted(set(p[0] for p in r["pass"]))) or "UI of its own"
    return "no_ui", ""


def main(content, ids_path, out):
    ids = [x.strip() for x in open(ids_path) if x.strip()]
    load_vanilla()
    res = {}
    for i, wid in enumerate(ids):
        r = scan_item(content, wid)
        r["draft"], r["draft_note"] = draft_class(r)
        res[wid] = r
    json.dump(res, open(out, "w", encoding="utf-8"), ensure_ascii=False, indent=0)


if __name__ == "__main__":
    main(*sys.argv[1:4])
