# ZeD-UI regression - 2026-12-02 08:56 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-02 08:56:40 |
| Finished | 2026-12-02 08:59:17 (2 min 37 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC1 1abdfefce2 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\zq_strip_scan.txt (3 scripts) |
| Result | **3/3 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 39815 to 39819 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 39818, 39819)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (4 written by the run removed, 0 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 2 |  |  |
| 2 | rt_kit.lua | rtk | PASS | 1 |  |  |
| 3 | zq_strip_scan.lua | zq_strip | PASS | 5 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 2 s

- go 39815 at 08:58:37

```text
[ZeD.QA] state #1 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pre the Lua console was open: closed
ZEDQA pre start
[ZeD.QA] run #1 ok=true
ZEDQA pre char true world true speed 1 ticks 60 frames 61
ZEDQA pre search overlay: enabled false, override false, manager false
ZEDQA layout pre default
ZEDQA pre layout char 1134,0 777x735 rolled false pinned true/true
ZEDQA pre layout world 1929,0 777x735 rolled false pinned true/true
ZEDQA pre ZeD version=1.0.0 dir=%USERPROFILE%\Zomboid\mods\ZeD-UI
ZEDQA pre tabs: Character loot | World loot
ZEDQA pre DONE
```

### 2. rt_kit.lua (`ZEDQA rtk`) - PASS, 1 s

- go 39816 at 08:58:43

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rtk kit ready: player 0, screen 3840x2160
[ZeD.QA] run #2 ok=true
ZEDQA rtk DONE
```

### 3. zq_strip_scan.lua (`ZEDQA zq_strip`) - PASS, 5 s

- go 39817 at 08:58:47

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA zq_strip start (8 steps)
[ZeD.QA] run #3 ok=true
ZEDQA zq_strip NOTE home: 925,13040,0
ZEDQA zq_strip NOTE picture Zomboid/Screenshots/zq_strip_before.png | the drag strip before the clearing
ZEDQA zq_strip NOTE car 1: Base.CarNormalSmashedFront at 917,13037 id 253 (wreck)
ZEDQA zq_strip NOTE car 2: Base.CarNormalSmashedFront at 954,13068 id 254 (wreck)
ZEDQA zq_strip NOTE cars: 2
ZEDQA zq_strip NOTE bodies: 20 zombies, 11 animals; live animals: 3
ZEDQA zq_strip NOTE ground item Base.BaseballBat x5
ZEDQA zq_strip NOTE ground item Base.BaseballBat_Broken x4
ZEDQA zq_strip NOTE ground item Base.Book x4
ZEDQA zq_strip NOTE ground item Base.BrokenGlass x2
ZEDQA zq_strip NOTE ground item Base.CarKey x133
ZEDQA zq_strip NOTE ground item Base.CigarettePack x1
ZEDQA zq_strip NOTE ground item Base.CigaretteSingle x1
ZEDQA zq_strip NOTE ground item Base.Disc_Retail x1
ZEDQA zq_strip NOTE ground item Base.Egg x15
ZEDQA zq_strip NOTE ground item Base.Glasses_Prescription x2
ZEDQA zq_strip NOTE ground item Base.KeyRing x15
ZEDQA zq_strip NOTE ground item Base.KeyRing_EagleFlag x2
ZEDQA zq_strip NOTE ground item Base.KeyRing_EightBall x1
ZEDQA zq_strip NOTE ground item Base.KeyRing_RubberDuck x1
ZEDQA zq_strip NOTE ground item Base.Lighter x1
ZEDQA zq_strip NOTE ground item Base.Log x8
ZEDQA zq_strip NOTE ground item Base.Pencil x1
ZEDQA zq_strip NOTE ground item Base.Saucepan x3
ZEDQA zq_strip NOTE ground item Base.SmashedBottle x3
ZEDQA zq_strip NOTE ground item Base.Splinters x10
ZEDQA zq_strip NOTE ground item Base.Spoon x8
ZEDQA zq_strip NOTE ground item Base.TinCanEmpty x15
ZEDQA zq_strip NOTE ground item Base.TreeBranch2 x18
ZEDQA zq_strip NOTE ground item Base.Twigs x28
ZEDQA zq_strip NOTE ground item Base.WoolRaw x10
ZEDQA zq_strip NOTE object x16 at 898,13062 902,13050 922,13080 929,13047
ZEDQA zq_strip NOTE object appliances_refrigeration_01_40 x4 at 885,13020 886,13020 887,13020 888,13020
ZEDQA zq_strip NOTE object brokenglass_1_3 x1 at 917,13030
ZEDQA zq_strip NOTE object crafted_04_120 x1 at 923,13043
ZEDQA zq_strip NOTE object d_generic_1_16 x2 at 901,13006 940,13077
ZEDQA zq_strip NOTE object d_generic_1_17 x1 at 925,13009
ZEDQA zq_strip NOTE object d_generic_1_18 x1 at 939,13076
ZEDQA zq_strip NOTE object d_generic_1_19 x2 at 901,13050 932,13028
ZEDQA zq_strip NOTE object d_generic_1_23 x3 at 928,13008 933,13067 934,13046
ZEDQA zq_strip NOTE object d_generic_1_25 x1 at 941,13009
ZEDQA zq_strip NOTE object d_generic_1_28 x1 at 934,13048
ZEDQA zq_strip NOTE object d_generic_1_29 x1 at 942,13007
ZEDQA zq_strip NOTE object d_generic_1_30 x1 at 924,13026
ZEDQA zq_strip NOTE object d_generic_1_80 x2 at 929,13008 934,13044
ZEDQA zq_strip NOTE object d_generic_1_81 x2 at 930,13027 931,13058
ZEDQA zq_strip NOTE object d_generic_1_82 x1 at 927,13057
ZEDQA zq_strip NOTE object d_generic_1_83 x1 at 943,13009
ZEDQA zq_strip NOTE object d_generic_1_84 x2 at 930,13057 933,13044
ZEDQA zq_strip NOTE object e_newgrass_1_100 x3 at 930,13009 934,13012 943,13074
ZEDQA zq_strip NOTE object e_newgrass_1_101 x7 at 901,13051 902,13007 939,13046 940,13060
ZEDQA zq_strip NOTE object e_newgrass_1_96 x4 at 925,13033 931,13010 932,13061 941,13078
ZEDQA zq_strip NOTE object e_newgrass_1_97 x6 at 929,13077 932,13045 934,13045 940,13046
ZEDQA zq_strip NOTE object e_newgrass_1_98 x10 at 924,13046 927,13058 930,13058 931,13028
ZEDQA zq_strip NOTE object e_newgrass_1_99 x7 at 924,13008 928,13023 933,13048 935,13012
ZEDQA zq_strip NOTE object e_redmaple_1_0 x1 at 931,13006
ZEDQA zq_strip NOTE object e_virginiapine_1_0 x1 at 932,13006
ZEDQA zq_strip NOTE object f_bushes_1_0 x15 at 921,13025 921,13050 922,13047 924,13037
ZEDQA zq_strip NOTE object f_bushes_1_1 x3 at 899,13057 900,13055 941,13006
ZEDQA zq_strip NOTE object f_bushes_1_2 x1 at 899,13079
ZEDQA zq_strip NOTE object f_bushes_1_3 x14 at 921,13049 924,13036 927,13044 927,13046
ZEDQA zq_strip NOTE object f_bushes_1_4 x17 at 898,13032 899,13032 900,13044 922,13045
ZEDQA zq_strip NOTE object f_bushes_1_6 x12 at 898,13005 898,13008 899,13063 900,13064
ZEDQA zq_strip NOTE object f_bushes_1_7 x21 at 898,13003 898,13046 899,13060 899,13080
ZEDQA zq_strip NOTE object fixtures_bathroom_01_14 x2 at 888,13054 889,13054
ZEDQA zq_strip NOTE object fixtures_bathroom_01_16 x2 at 888,13031 889,13031
ZEDQA zq_strip NOTE object fixtures_counters_01_35 x4 at 885,13023 885,13024 885,13025 885,13026
ZEDQA zq_strip NOTE object fixtures_doors_01_32 x1 at 890,13018
ZEDQA zq_strip NOTE object fixtures_doors_01_40 x3 at 886,13002 886,13006 886,13010
ZEDQA zq_strip NOTE object fixtures_doors_01_48 x5 at 893,13019 893,13040 893,13045 893,13066
ZEDQA zq_strip NOTE object fixtures_doors_01_50 x1 at 893,13014
ZEDQA zq_strip NOTE object fixtures_doors_01_56 x7 at 888,13075 964,13011 964,13023 964,13035
ZEDQA zq_strip NOTE object fixtures_doors_01_57 x1 at 888,13068
ZEDQA zq_strip NOTE object fixtures_doors_02_40 x1 at 890,13010
ZEDQA zq_strip NOTE object fixtures_doors_02_44 x1 at 890,13011
ZEDQA zq_strip NOTE object fixtures_doors_frames_01_0 x6 at 964,13011 964,13023 964,13035 964,13047
ZEDQA zq_strip NOTE object fixtures_doors_frames_01_24 x1 at 890,13011
ZEDQA zq_strip NOTE object fixtures_doors_frames_01_25 x1 at 890,13010
ZEDQA zq_strip NOTE object fixtures_railings_01_59 x6 at 893,13016 893,13018 893,13042 893,13044
ZEDQA zq_strip NOTE object fixtures_railings_01_60 x6 at 894,13016 894,13018 894,13042 894,13044
ZEDQA zq_strip NOTE object fixtures_railings_01_61 x7 at 885,13013 895,13016 895,13018 895,13042
ZEDQA zq_strip NOTE object fixtures_sinks_01_33 x1 at 889,13020
ZEDQA zq_strip NOTE object fixtures_sinks_01_6 x14 at 887,13035 887,13036 887,13037 887,13038
ZEDQA zq_strip NOTE object fixtures_stairs_01_0 x1 at 885,13012
ZEDQA zq_strip NOTE object fixtures_stairs_01_48 x6 at 895,13016 895,13017 895,13042 895,13043
ZEDQA zq_strip NOTE object fixtures_stairs_01_49 x6 at 894,13016 894,13017 894,13042 894,13043
ZEDQA zq_strip NOTE object fixtures_stairs_01_50 x6 at 893,13016 893,13017 893,13042 893,13043
ZEDQA zq_strip NOTE object furniture_shelving_01_24 x7 at 964,13005 964,13017 964,13029 964,13041
ZEDQA zq_strip NOTE object furniture_shelving_01_25 x7 at 964,13004 964,13016 964,13028 964,13040
ZEDQA zq_strip NOTE object furniture_shelving_01_27 x1 at 885,13076
ZEDQA zq_strip NOTE object furniture_tables_high_01_48 x1 at 885,13075
ZEDQA zq_strip NOTE object furniture_tables_high_01_49 x1 at 885,13074
ZEDQA zq_strip NOTE object industry_02_165 x1 at 885,13070
ZEDQA zq_strip NOTE object industry_02_72 x2 at 888,13071 888,13073
ZEDQA zq_strip NOTE object industry_02_73 x2 at 889,13071 889,13073
ZEDQA zq_strip NOTE object industry_02_74 x2 at 888,13070 888,13072
ZEDQA zq_strip NOTE object industry_02_75 x2 at 889,13070 889,13072
ZEDQA zq_strip NOTE object industry_03_24 x1 at 964,13038
ZEDQA zq_strip NOTE object lighting_indoor_01_0 x3 at 885,13004 885,13008 885,13012
ZEDQA zq_strip NOTE object lighting_indoor_01_2 x4 at 887,13076 889,13019 889,13046 889,13061
ZEDQA zq_strip NOTE object lighting_indoor_01_24 x6 at 964,13011 964,13023 964,13035 964,13047
ZEDQA zq_strip NOTE object lighting_indoor_01_3 x1 at 889,13067
ZEDQA zq_strip NOTE object lighting_indoor_01_7 x1 at 889,13039
ZEDQA zq_strip NOTE object lighting_outdoor_01_17 x9 at 902,13009 902,13043 902,13077 921,13009
ZEDQA zq_strip NOTE object lighting_outdoor_01_33 x6 at 893,13015 893,13018 893,13041 893,13044
ZEDQA zq_strip NOTE object lighting_outdoor_01_37 x6 at 963,13010 963,13022 963,13034 963,13046
ZEDQA zq_strip NOTE object location_business_machinery_01_33 x3 at 964,13001 964,13037 964,13063
ZEDQA zq_strip NOTE object location_business_office_generic_01_53 x1 at 886,13027
ZEDQA zq_strip NOTE object location_business_office_generic_01_54 x1 at 887,13027
ZEDQA zq_strip NOTE object location_business_office_generic_01_55 x2 at 885,13027 888,13027
ZEDQA zq_strip NOTE object location_community_school_01_34 x1 at 886,13026
ZEDQA zq_strip NOTE object location_farm_accesories_01_34 x1 at 922,13044
ZEDQA zq_strip NOTE object location_farm_accesories_01_35 x1 at 922,13043
ZEDQA zq_strip NOTE object location_farm_accesories_01_42 x1 at 928,13042
ZEDQA zq_strip NOTE object location_farm_accesories_01_43 x1 at 928,13041
ZEDQA zq_strip NOTE object location_farm_accesories_01_46 x1 at 927,13042
ZEDQA zq_strip NOTE object location_farm_accesories_01_47 x1 at 928,13042
ZEDQA zq_strip NOTE object location_farm_accesories_01_48 x1 at 927,13042
ZEDQA zq_strip NOTE object location_farm_accesories_01_49 x1 at 927,13041
ZEDQA zq_strip NOTE object location_hospitality_sunstarmotel_02_23 x14 at 887,13035 887,13036 887,13037 887,13038
ZEDQA zq_strip NOTE object location_restaurant_generic_01_16 x1 at 887,13025
ZEDQA zq_strip NOTE object location_restaurant_generic_01_17 x1 at 888,13025
ZEDQA zq_strip NOTE object location_restaurant_generic_01_18 x1 at 888,13024
ZEDQA zq_strip NOTE object location_restaurant_generic_01_19 x1 at 888,13023
ZEDQA zq_strip NOTE object location_restaurant_spiffos_01_0 x6 at 890,13055 890,13059 890,13061 890,13065
ZEDQA zq_strip NOTE object location_restaurant_spiffos_01_2 x1 at 890,13060
ZEDQA zq_strip NOTE object location_restaurant_spiffos_01_22 x1 at 890,13068
ZEDQA zq_strip NOTE object location_restaurant_spiffos_01_30 x1 at 889,13065
ZEDQA zq_strip NOTE object location_restaurant_spiffos_01_4 x2 at 890,13058 890,13064
ZEDQA zq_strip NOTE object location_restaurant_spiffos_01_41 x5 at 885,13066 886,13066 887,13066 888,13066
ZEDQA zq_strip NOTE object location_restaurant_spiffos_01_48 x1 at 890,13060
ZEDQA zq_strip NOTE object location_restaurant_spiffos_01_5 x2 at 890,13057 890,13063
ZEDQA zq_strip NOTE object location_restaurant_spiffos_01_6 x2 at 890,13056 890,13062
ZEDQA zq_strip NOTE object location_restaurant_spiffos_01_9 x5 at 885,13055 886,13055 887,13055 888,13055
ZEDQA zq_strip NOTE object location_restaurant_spiffos_02_16 x1 at 885,13065
ZEDQA zq_strip NOTE object location_restaurant_spiffos_02_17 x1 at 885,13064
ZEDQA zq_strip NOTE object location_restaurant_spiffos_02_18 x1 at 887,13065
ZEDQA zq_strip NOTE object location_restaurant_spiffos_02_19 x1 at 887,13064
ZEDQA zq_strip NOTE object location_restaurant_spiffos_02_20 x2 at 885,13055 888,13055
ZEDQA zq_strip NOTE object location_restaurant_spiffos_02_21 x2 at 886,13055 889,13055
ZEDQA zq_strip NOTE object location_restaurant_spiffos_02_25 x2 at 885,13060 885,13061
ZEDQA zq_strip NOTE object location_restaurant_spiffos_02_26 x4 at 885,13057 886,13057 888,13057 889,13057
ZEDQA zq_strip NOTE object location_restaurant_spiffos_02_27 x2 at 887,13060 887,13061
ZEDQA zq_strip NOTE object location_restaurant_spiffos_02_34 x1 at 886,13061
ZEDQA zq_strip NOTE object location_restaurant_spiffos_02_35 x1 at 886,13060
ZEDQA zq_strip NOTE object location_restaurant_spiffos_02_36 x1 at 886,13065
ZEDQA zq_strip NOTE object location_restaurant_spiffos_02_37 x1 at 886,13064
ZEDQA zq_strip NOTE object location_restaurant_spiffos_02_38 x2 at 885,13056 888,13056
ZEDQA zq_strip NOTE object location_restaurant_spiffos_02_39 x2 at 886,13056 889,13056
ZEDQA zq_strip NOTE object location_restaurant_spiffos_02_54 x1 at 890,13066
ZEDQA zq_strip NOTE object location_restaurant_spiffos_02_55 x1 at 890,13065
ZEDQA zq_strip NOTE object location_shop_accessories_01_9 x2 at 885,13024 885,13025
ZEDQA zq_strip NOTE object location_shop_fossoil_01_11 x2 at 885,13023 885,13026
ZEDQA zq_strip NOTE object street_decoration_01_24 x2 at 902,13026 902,13060
ZEDQA zq_strip NOTE object trash_01_0 x1 at 890,13020
ZEDQA zq_strip NOTE object trash_01_17 x1 at 888,13026
ZEDQA zq_strip NOTE object trash_01_9 x1 at 885,13053
ZEDQA zq_strip NOTE object trashcontainers_01_17 x5 at 964,13002 964,13027 964,13039 964,13062
ZEDQA zq_strip NOTE object trashcontainers_01_18 x4 at 888,13031 888,13054 889,13031 889,13054
ZEDQA zq_strip NOTE object vegetation_indoor_01_8 x1 at 889,13015
ZEDQA zq_strip NOTE object walls_commercial_01_16 x13 at 890,13000 890,13001 890,13002 890,13003
ZEDQA zq_strip NOTE object walls_commercial_01_32 x9 at 886,13000 886,13001 886,13003 886,13004
ZEDQA zq_strip NOTE object walls_commercial_01_42 x3 at 886,13002 886,13006 886,13010
ZEDQA zq_strip NOTE object walls_decoration_01_66 x31 at 893,13001 893,13003 893,13005 893,13007
ZEDQA zq_strip NOTE object walls_decoration_01_67 x32 at 893,13000 893,13002 893,13004 893,13006
ZEDQA zq_strip NOTE object walls_exterior_roofs_08_27 x6 at 893,13016 893,13018 893,13042 893,13044
ZEDQA zq_strip NOTE object walls_exterior_roofs_08_28 x6 at 894,13016 894,13018 894,13042 894,13044
ZEDQA zq_strip NOTE object walls_exterior_roofs_08_29 x6 at 895,13016 895,13018 895,13042 895,13044
ZEDQA zq_strip NOTE object walls_garage_02_0 x6 at 964,13009 964,13021 964,13033 964,13045
ZEDQA zq_strip NOTE object walls_garage_02_1 x7 at 964,13008 964,13020 964,13032 964,13044
ZEDQA zq_strip NOTE object walls_garage_02_2 x7 at 964,13007 964,13019 964,13031 964,13043
ZEDQA zq_strip NOTE object walls_interior_bathroom_01_16 x13 at 888,13035 888,13036 888,13037 888,13038
ZEDQA zq_strip NOTE object walls_interior_bathroom_01_17 x9 at 885,13031 885,13044 886,13031 886,13044
ZEDQA zq_strip NOTE object walls_interior_bathroom_01_18 x1 at 888,13044
ZEDQA zq_strip NOTE object walls_interior_bathroom_01_19 x2 at 888,13051 890,13044
ZEDQA zq_strip NOTE object walls_interior_house_02_49 x17 at 885,13020 885,13070 886,13020 886,13070
ZEDQA zq_strip NOTE object walls_interior_house_02_50 x7 at 964,13006 964,13018 964,13030 964,13042
ZEDQA zq_strip NOTE object walls_interior_house_02_58 x6 at 964,13011 964,13023 964,13035 964,13047
ZEDQA zq_strip NOTE object walls_interior_house_03_20 x12 at 893,13015 893,13016 893,13017 893,13018
ZEDQA zq_strip NOTE object walls_interior_house_03_30 x6 at 893,13014 893,13019 893,13040 893,13045
ZEDQA zq_strip NOTE object walls_interior_house_03_33 x28 at 885,13004 885,13008 885,13012 885,13016
ZEDQA zq_strip NOTE object walls_interior_house_03_34 x1 at 888,13074
ZEDQA zq_strip NOTE object walls_interior_house_03_35 x5 at 886,13012 890,13016 890,13027 890,13040
ZEDQA zq_strip NOTE object walls_interior_house_03_42 x2 at 888,13075 890,13018
ZEDQA zq_strip NOTE object walls_interior_house_03_43 x1 at 888,13068
ZEDQA zq_strip NOTE rare object kinds: 154
ZEDQA zq_strip end: 0 pass, 0 fail, 0 skipped
ZEDQA zq_strip VERDICT PASS 0
ZEDQA zq_strip DONE
```

## Console errors outside scripts

ERROR lines from launch to quit that fall in no script's window, once each (count first).

```text
    1x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/mainfont_0.png
    1x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/mainfont2_0.png
    1x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/fonts/zomboidDialogue.bmfc_0.png
    3x ERROR: General f:N at FluidContainerScript.load > Sanitizing container name 'Large Bucket', name may not contain whitespaces.
    3x ERROR: General f:N at FluidContainerScript.load > Sanitizing container name 'Fuel Pump', name may not contain whitespaces.
    1x ERROR: General f:N at CraftRecipeComponentScript.getIconTexture> CraftRecipeComponentScript: Recipe Piano missing UiConfigScript - falling back to SpriteConfigScript first world object face for recipe icon.
    1x ERROR: Lua f:N at Lua(Vanilla).handleMannequinZone > ERROR: Mannequin zone missing properties in media/maps/Muldraugh, KY/objects.lua coords: 13583, 1299, 0
    1x ERROR: General f:N at Basements.mergeRoomsOntoMetaCell > duplicate RoomDef.metaID for room at 10707,9484,0
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #231 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #327914 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #327911 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #655594 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at LuaManager.getFunctionObject > no such function "Vehicles.Init.Radio"
```
