#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <sdktools>

#define PLUGIN_VERSION "1.1.0"

#define SPAWN_CONFIG_REL "configs/l4d2_cyberzoio_witch_poledance_spawns.cfg"

#define MAX_GRID_DIM   3
#define MAX_TILES      (MAX_GRID_DIM * MAX_GRID_DIM)
#define NUM_SPOTS      4

// Modelos nativos de L4D2 para a base do piso (0 = sem prop, apenas neon + glow)
static const char g_sTileModels[][] =
{
    "",                                         // 0: Puro neon infinity-mirror (3 camadas) + glow
    "models/props_crates/static_crate_40.mdl",  // 1: Base quadrada solida 40x40 enterrada
    "models/props/cs_office/light_inset.mdl",   // 2: Luminaria redonda office
    "models/props/de_train/light_inset.mdl"     // 3: Luminaria industrial train
};

static const float g_fTileZOffset[] =
{
    0.0,
    -18.5,  // static_crate_40 (deixa ~1.5u acima do chao formando piso quadrado)
    1.5,
    1.5
};

static const float g_fTileRollOffset[] =
{
    0.0,
    0.0,
    180.0,
    180.0
};

// Modelos nativos oficiais de L4D2 para o tubo (poledance)
static const char g_sPoleModels[][] =
{
    "models/props_pipes/hotel_pipe007.mdl",                // 1: Cano reto do hotel (padrao)
    "models/props_street/flagpole.mdl",                    // 2: Mastro metalico cilindrico liso
    "models/props_fairgrounds/fairgrounds_flagpole01.mdl", // 3: Mastro metalico liso (fairgrounds)
    "models/props_downtown/sign_post.mdl",                 // 4: Poste metalico reto
    "models/props_urban/fence_post002.mdl",                // 5: Tubo metalico cilindrico fino
    "models/props_urban/fence_post001.mdl",                // 6: Tubo metalico cilindrico medio
    "models/props_waterfront/railing01_post_end.mdl",      // 7: Poste metalico de guarda-corpo
    "models/props_fairgrounds/bumpercar_pole.mdl"          // 8: Tubo fino de carrinho bate-bate
};

static const char g_sPoleNames[][] =
{
    "hotel_pipe007 (cano reto hotel)",
    "flagpole (mastro metalico liso)",
    "fairgrounds_flagpole01 (mastro liso 2)",
    "sign_post (poste metalico reto)",
    "fence_post002 (tubo cilindrico fino)",
    "fence_post001 (tubo cilindrico medio)",
    "railing01_post_end (poste guarda-corpo)",
    "bumpercar_pole (tubo fino bate-bate)"
};

static const float g_fPoleZOffset[] =
{
    0.0,
    0.0,
    0.0,
    0.0,
    0.0,
    0.0,
    0.0,
    0.0
};

// Ordem circular (sentido horario) pelos quadrados da extremidade
static const int g_iRingOrder3x3[8] = { 0, 1, 2, 5, 8, 7, 6, 3 };
static const int g_iRingOrder2x2[4] = { 0, 1, 3, 2 };

// Paleta de cores neon em transicao suave para girar na extremidade
static const int g_iDiscoColors[][4] =
{
    { 255,   0, 220, 255 }, // 0: Magenta / Rosa Neon
    { 255,  20, 110, 255 }, // 1: Rosa Choque
    { 255, 110,   0, 255 }, // 2: Laranja Neon
    { 255, 225,   0, 255 }, // 3: Amarelo Vibrante
    {  40, 255,  60, 255 }, // 4: Verde Limao
    {   0, 255, 180, 255 }, // 5: Turquesa
    {   0, 230, 255, 255 }, // 6: Ciano Eletrico
    { 150,  30, 255, 255 }  // 7: Roxo Ultravioleta
};

#define NUM_DISCO_COLORS 8

// Modelos da Witch (normal e noiva)
static const char g_sWitchModels[][] =
{
    "models/infected/witch.mdl",
    "models/infected/witch_bride.mdl"
};

// Prop de holofote no topo do tubo
#define SPOTLIGHT_MODEL "models/props_fairgrounds/single_light.mdl"

// Materiais de efeitos nativos
#define BEAM_MATERIAL   "materials/sprites/laserbeam.vmt"
#define GLOW_MATERIAL   "materials/sprites/light_glow02.vmt"
#define SMOKE_MATERIAL  "particle/SmokeStack.vmt"

// Estado do palco atual
bool g_bStageActive = false;
float g_vStageOrigin[3];
float g_fStageYaw = 0.0;

int g_iGridDim = 3;         // 3 = 3x3 (9 quadrados), 2 = 2x2 (4 quadrados)
int g_iTileStyle = 0;       // 0 = puro neon infinity-mirror, 1 = crate 40x40, 2..3 = luminarias
int g_iPoleStyle = 0;       // 0..7 (0 = hotel_pipe007)
float g_fPoleCustomZ = 0.0;
float g_fPoleCustomPitch = 0.0;
float g_fPoleCustomRoll = 0.0;
float g_fTileSize = 30.0;   // Espacamento / largura de cada quadrado em units (3x3 = 90x90)
bool g_bDiscoAnimate = true;
int g_iColorStep = 0;
int g_iDrawCursor = 0;      // Desenha 1 quadrado por tick (12 TE < 32 limite do Source Engine)

// Referencias das entidades spawnadas
int g_iTilePropRefs[MAX_TILES];
int g_iTileGlowRefs[MAX_TILES];
float g_vTileCenters[MAX_TILES][3];
int g_iTileCount = 0;

int g_iPolePropRef = INVALID_ENT_REFERENCE;
int g_iCenterLightRef = INVALID_ENT_REFERENCE;
int g_iSmokeRef = INVALID_ENT_REFERENCE;
int g_iWitchPropRef = INVALID_ENT_REFERENCE;
int g_iSpotRefs[NUM_SPOTS];
int g_iSpotPropRefs[NUM_SPOTS];
int g_iSpotSkin = 1;        // Skin dos holofotes (0=padrao, 1=aceso)
float g_vSpotOrigins[NUM_SPOTS][3];
int g_iSmokeAlpha = 128;    // ~50% de transparencia (0 = desligada, 255 = opaca)

// Estado da Witch girando no poste
int g_iWitchModelIdx = 0;        // 0 = normal, 1 = noiva (witch_bride)
int g_iWitchSequence = 52;       // Sequencia padrao calibrada (pose segurando o poste)
float g_fWitchCycle = 0.0;       // Frame inicial/fixo da animacao (usado quando rate == 0.0)
float g_fWitchAnimRate = 0.64;   // Velocidade da animacao da Witch (calibrado)
float g_fWitchOrbitAngle = 0.0;  // Angulo atual ao redor do poste (graus)
float g_fWitchOrbitSpeed = -48.0;// Velocidade de giro ao redor do poste (graus/seg)
float g_fWitchRadius = 3.0;      // Distancia do centro do poste (units)
float g_fWitchSideOffset = 6.5;  // Deslocamento lateral tangencial para encaixar mao/pernas no tubo
float g_fWitchBaseZ = 18.0;      // Altura base da Witch no poste (units)
float g_fWitchBobAmp = 5.0;      // Amplitude de sobe-e-desce suave no poste (units)
float g_fWitchBobPhase = 0.0;
float g_fWitchYawOffset = 164.0; // Orientacao Yaw calibrada para encaixar a mao no tubo
float g_fWitchPitch = -7.0;      // Inclinacao calibrada
float g_fWitchRoll = -14.0;      // Inclinacao lateral calibrada no poste
float g_fLastFrameTime = 0.0;

// Estado do menu de calibracao
float g_fMenuStep = 1.0;         // Passo de ajuste de posicao (0.5, 1.0, 2.0, 5.0)
bool g_bWitchPaused = false;
float g_fSavedSpeed = -48.0;
float g_fSavedBob = 5.0;

int g_iBeamSprite = -1;
Handle g_hStageTimer = null;
Handle g_hMusicLoopTimer = null;
Handle g_hTriggerTimer = null;
char g_sActiveMusicPath[PLATFORM_MAX_PATH];

// Estado de spawn salvo por mapa e gatilho por aproximacao
bool g_bHasSavedSpawn = false;
bool g_bTriggerArmed = false;
float g_vSavedOrigin[3];
float g_fSavedYaw = 0.0;
bool g_bSavedHasTriggerOrigin = false;
float g_vSavedTriggerOrigin[3];
bool g_bSavedHasTriggerBox = false;
float g_vSavedTriggerSize[3];
float g_fSavedTriggerDist = 0.0;
float g_fSavedTriggerAutoStop = -1.0;

// ConVars de musica ambiente 3D, gatilho por aproximacao e posicao da Witch
ConVar g_cvMusicEnable;
ConVar g_cvMusicPath;
ConVar g_cvMusicDuration;
ConVar g_cvMusicVolume;
ConVar g_cvMusicLevel;
ConVar g_cvMusicDownload;
ConVar g_cvSpotsEnable;
ConVar g_cvSpotsZ;
ConVar g_cvSpotsPitch;
ConVar g_cvSpotsAlpha;
ConVar g_cvFloorAlpha;
ConVar g_cvTriggerEnable;
ConVar g_cvTriggerDist;
ConVar g_cvTriggerAutoStop;

ConVar g_cvWitchModel;
ConVar g_cvWitchSeq;
ConVar g_cvWitchCycle;
ConVar g_cvWitchRate;
ConVar g_cvWitchDist;
ConVar g_cvWitchSide;
ConVar g_cvWitchZ;
ConVar g_cvWitchBob;
ConVar g_cvWitchSpeed;
ConVar g_cvWitchYaw;
ConVar g_cvWitchPitch;
ConVar g_cvWitchRoll;

public Plugin myinfo =
{
    name        = "[L4D2] Witch Poledance",
    author      = "CyberZoio",
    description = "Evento de Witch dancando no poledance com piso de discoteca neon, fumaca colorida, holofotes giratorios, musica 3D e gatilho por aproximacao.",
    version     = PLUGIN_VERSION,
    url         = ""
};

public void OnPluginStart()
{
    ResetEntityRefs();

    RegAdminCmd("sm_poledance",       Cmd_SpawnStage,  ADMFLAG_GENERIC, "Spawna o piso de discoteca e o tubo onde voce esta mirando.");
    RegAdminCmd("sm_poledance_del",   Cmd_DeleteStage, ADMFLAG_GENERIC, "Remove o piso de discoteca e o tubo.");
    RegAdminCmd("sm_poledance_grid",  Cmd_SetGrid,     ADMFLAG_GENERIC, "Define o grid: 2 (2x2 = 4 quadrados) ou 3 (3x3 = 9 quadrados).");
    RegAdminCmd("sm_poledance_tile",  Cmd_SetTile,     ADMFLAG_GENERIC, "Troca a base do piso (0=puro neon, 1=quadrado solido 40x40, 2-3=luminarias).");
    RegAdminCmd("sm_poledance_pole",     Cmd_SetPole,     ADMFLAG_GENERIC, "Troca o modelo do tubo (1 a 8).");
    RegAdminCmd("sm_poledance_pole_z",   Cmd_SetPoleZ,    ADMFLAG_GENERIC, "Ajusta a altura Z do tubo (ex: !poledance_pole_z 48).");
    RegAdminCmd("sm_poledance_pole_rot", Cmd_SetPoleRot,  ADMFLAG_GENERIC, "Ajusta rotacao pitch/roll do tubo (ex: !poledance_pole_rot 90 0).");
    RegAdminCmd("sm_poledance_size",  Cmd_SetSize,     ADMFLAG_GENERIC, "Ajusta o tamanho/espacamento dos quadrados em units (ex: 44.0).");
    RegAdminCmd("sm_poledance_disco",       Cmd_ToggleDisco,    ADMFLAG_GENERIC, "Liga/desliga a animacao de cores da pista.");
    RegAdminCmd("sm_poledance_smoke",       Cmd_SetSmoke,       ADMFLAG_GENERIC, "Ajusta transparencia da fumaca baixa (0=off, 128=50%, 255=max).");
    RegAdminCmd("sm_poledance_music",       Cmd_ToggleMusic,    ADMFLAG_GENERIC, "Liga/desliga a musica ambiente 3D do palco.");
    RegAdminCmd("sm_poledance_spots",       Cmd_ToggleSpots,    ADMFLAG_GENERIC, "Liga/desliga os spots de luz coloridos do topo.");
    RegAdminCmd("sm_poledance_spot_skin",   Cmd_SetSpotSkin,    ADMFLAG_GENERIC, "Troca a skin dos holofotes (ex: !poledance_spot_skin 0 ou 1).");
    RegAdminCmd("sm_poledance_anim",        Cmd_SetWitchAnim,   ADMFLAG_GENERIC, "Troca a animacao da Witch: numero, '+' (proxima) ou '-' (anterior).");
    RegAdminCmd("sm_poledance_anim_speed",  Cmd_SetAnimSpeed,   ADMFLAG_GENERIC, "Ajusta velocidade da animacao da Witch (ex: 0.5, 1.0, 0.0=pose).");
    RegAdminCmd("sm_poledance_witch_model", Cmd_ToggleWitchMdl, ADMFLAG_GENERIC, "Alterna entre Witch normal e Witch Noiva.");
    RegAdminCmd("sm_poledance_witch_dist",  Cmd_SetWitchDist,   ADMFLAG_GENERIC, "Ajusta distancia da Witch ate o poste (padrao: 7.0).");
    RegAdminCmd("sm_poledance_witch_side",  Cmd_SetWitchSide,   ADMFLAG_GENERIC, "Ajusta deslocamento lateral tangencial da Witch no poste (padrao: 2.5).");
    RegAdminCmd("sm_poledance_witch_z",     Cmd_SetWitchZ,      ADMFLAG_GENERIC, "Ajusta altura Z base da Witch e sobe-desce (ex: !poledance_witch_z 10 5).");
    RegAdminCmd("sm_poledance_witch_speed", Cmd_SetWitchSpeed,  ADMFLAG_GENERIC, "Ajusta velocidade de giro da Witch no poste em graus/s (padrao: 48.0).");
    RegAdminCmd("sm_poledance_witch_yaw",   Cmd_SetWitchYaw,    ADMFLAG_GENERIC, "Ajusta direcao da Witch (180=frente pro poste, 0=costas, 90=lado).");
    RegAdminCmd("sm_poledance_witch_rot",   Cmd_SetWitchRot,    ADMFLAG_GENERIC, "Ajusta inclinacao pitch/roll da Witch no poste (ex: !poledance_witch_rot -15 6).");
    RegAdminCmd("sm_poledance_witch_info",  Cmd_WitchInfo,      ADMFLAG_GENERIC, "Mostra todos os parametros atuais da Witch para calibracao.");
    RegAdminCmd("sm_poledance_menu",        Cmd_WitchMenu,      ADMFLAG_GENERIC, "Abre o menu interativo de posicionamento X/Y/Z e rotacao da Witch.");
    RegAdminCmd("sm_poledance_save",        Cmd_SaveMapSpawn,   ADMFLAG_GENERIC, "Salva o spawn do mapa atual (opcional: <raio> ou <X> <Y> <Z>).");
    RegAdminCmd("sm_poledance_unsave",      Cmd_DeleteMapSpawn, ADMFLAG_GENERIC, "Remove o spawn salvo do mapa atual.");

    g_cvMusicEnable   = CreateConVar("l4d2_poledance_music_enable",    "1",                                             "Liga (1) ou desliga (0) a musica ambiente 3D do palco.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    g_cvMusicPath     = CreateConVar("l4d2_poledance_music_path",      "music/flu/jukebox/save_me_some_sugar_mono.wav", "Caminho da musica (relativo a pasta sound/, aceita .mp3 ou .wav). Ex: poledance/musica.mp3");
    g_cvMusicDuration = CreateConVar("l4d2_poledance_music_loop_time", "297.0",                                         "Tempo em segundos da musica para repetir o loop (ex: 4m57s = 297.0 | 0 = toca 1 vez sem loop).", FCVAR_NOTIFY, true, 0.0);
    g_cvMusicVolume   = CreateConVar("l4d2_poledance_music_volume",   "0.85",                                 "Volume da musica ambiente 3D (0.0 a 1.0).", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    g_cvMusicLevel    = CreateConVar("l4d2_poledance_music_level",    "75",                                   "Alcance 3D do som em dB (60=curto, 75=medio, 85=amplo, 95=longe).", FCVAR_NOTIFY, true, 40.0, true, 140.0);
    g_cvMusicDownload = CreateConVar("l4d2_poledance_music_download", "1",                                    "Adiciona automaticamente sound/<caminho> na DownloadsTable para FastDL se o arquivo existir (1=sim, 0=nao).", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    g_cvSpotsEnable   = CreateConVar("l4d2_poledance_spots_enable",   "1",                                    "Liga (1) ou desliga (0) os 4 spots de luz coloridos do topo.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    g_cvSpotsZ        = CreateConVar("l4d2_poledance_spots_z",        "125.0",                                "Altura dos holofotes no topo do tubo em units (padrao: 125.0).", FCVAR_NOTIFY, true, 40.0);
    g_cvSpotsPitch    = CreateConVar("l4d2_poledance_spots_pitch",    "-75.0",                                "Inclinacao Pitch do prop single_light para alinhar com os feixes de luz.", FCVAR_NOTIFY);
    g_cvSpotsAlpha    = CreateConVar("l4d2_poledance_spots_alpha",    "64",                                   "Transparencia das luzes dos holofotes (0=invisivel, 64=25%, 128=50%, 255=maximo).", FCVAR_NOTIFY, true, 0.0, true, 255.0);
    g_cvFloorAlpha    = CreateConVar("l4d2_poledance_floor_alpha",    "64",                                   "Transparencia das luzes e base do piso de discoteca (0=invisivel, 64=25%, 128=50%, 255=maximo).", FCVAR_NOTIFY, true, 0.0, true, 255.0);

    // ConVars de gatilho por aproximacao para spawns salvos por mapa
    g_cvTriggerEnable   = CreateConVar("l4d2_poledance_trigger_enable",   "1",     "Gatilho por aproximacao para spawns salvos: 1=ativa ao aproximar, 0=spawna no inicio do round.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    g_cvTriggerDist     = CreateConVar("l4d2_poledance_trigger_distance", "350.0", "Distancia em units de um sobrevivente vivo para ativar o evento por aproximacao.", FCVAR_NOTIFY, true, 50.0, true, 2500.0);
    g_cvTriggerAutoStop = CreateConVar("l4d2_poledance_trigger_autostop", "0.0",   "Distancia para desligar o evento quando todos se afastarem (0 = permanece ativo ate fim do round).", FCVAR_NOTIFY, true, 0.0, true, 5000.0);

    g_cvMusicEnable.AddChangeHook(OnMusicConVarChanged);
    g_cvMusicPath.AddChangeHook(OnMusicConVarChanged);
    g_cvMusicDuration.AddChangeHook(OnMusicConVarChanged);
    g_cvMusicVolume.AddChangeHook(OnMusicConVarChanged);
    g_cvMusicLevel.AddChangeHook(OnMusicConVarChanged);
    g_cvSpotsEnable.AddChangeHook(OnSpotsConVarChanged);
    g_cvSpotsZ.AddChangeHook(OnSpotsConVarChanged);
    g_cvSpotsPitch.AddChangeHook(OnSpotsConVarChanged);
    g_cvSpotsAlpha.AddChangeHook(OnSpotsConVarChanged);
    g_cvFloorAlpha.AddChangeHook(OnFloorConVarChanged);

    // ConVars de posicionamento e animacao da Witch (atualizam em tempo real!)
    g_cvWitchModel = CreateConVar("l4d2_poledance_witch_model", "0",     "Modelo da Witch: 0=normal, 1=noiva (witch_bride).", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    g_cvWitchSeq   = CreateConVar("l4d2_poledance_witch_seq",   "52",    "Indice m_nSequence da animacao da Witch.", FCVAR_NOTIFY, true, 0.0);
    g_cvWitchCycle = CreateConVar("l4d2_poledance_witch_cycle", "0.0",   "Frame inicial/fixo da animacao (0.0 a 1.0, usado quando rate=0).", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    g_cvWitchRate  = CreateConVar("l4d2_poledance_witch_rate",  "0.64",  "Velocidade da animacao da Witch (0.0 = congela no frame definido em cycle).", FCVAR_NOTIFY);
    g_cvWitchDist  = CreateConVar("l4d2_poledance_witch_dist",  "3.0",   "Distancia radial da Witch ate o centro do tubo (units).", FCVAR_NOTIFY);
    g_cvWitchSide  = CreateConVar("l4d2_poledance_witch_side",  "6.5",   "Deslocamento lateral (esquerda/direita) da Witch no tubo (units).", FCVAR_NOTIFY);
    g_cvWitchZ     = CreateConVar("l4d2_poledance_witch_z",     "18.0",  "Altura Z base da Witch no tubo (units).", FCVAR_NOTIFY);
    g_cvWitchBob   = CreateConVar("l4d2_poledance_witch_bob",   "5.0",   "Amplitude do sobe-e-desce da Witch no tubo (0 = altura fixa).", FCVAR_NOTIFY);
    g_cvWitchSpeed = CreateConVar("l4d2_poledance_witch_speed", "-48.0", "Velocidade de giro da Witch no tubo em graus/s (0 = parada).", FCVAR_NOTIFY);
    g_cvWitchYaw   = CreateConVar("l4d2_poledance_witch_yaw",   "164.0", "Orientacao Yaw da Witch relativa ao tubo (180=frente, 0=costas, 90=lado).", FCVAR_NOTIFY);
    g_cvWitchPitch = CreateConVar("l4d2_poledance_witch_pitch", "-7.0",  "Inclinacao Pitch da Witch (negativo=tronco para tras, positivo=para frente).", FCVAR_NOTIFY);
    g_cvWitchRoll  = CreateConVar("l4d2_poledance_witch_roll",  "-14.0", "Inclinacao lateral Roll da Witch no tubo.", FCVAR_NOTIFY);

    g_cvWitchModel.AddChangeHook(OnWitchConVarChanged);
    g_cvWitchSeq.AddChangeHook(OnWitchConVarChanged);
    g_cvWitchCycle.AddChangeHook(OnWitchConVarChanged);
    g_cvWitchRate.AddChangeHook(OnWitchConVarChanged);
    g_cvWitchDist.AddChangeHook(OnWitchConVarChanged);
    g_cvWitchSide.AddChangeHook(OnWitchConVarChanged);
    g_cvWitchZ.AddChangeHook(OnWitchConVarChanged);
    g_cvWitchBob.AddChangeHook(OnWitchConVarChanged);
    g_cvWitchSpeed.AddChangeHook(OnWitchConVarChanged);
    g_cvWitchYaw.AddChangeHook(OnWitchConVarChanged);
    g_cvWitchPitch.AddChangeHook(OnWitchConVarChanged);
    g_cvWitchRoll.AddChangeHook(OnWitchConVarChanged);

    HookEvent("round_start", Event_RoundStart, EventHookMode_PostNoCopy);
    HookEvent("round_end",   Event_RoundEnd,   EventHookMode_PostNoCopy);

    AutoExecConfig(true, "l4d2_cyberzoio_witch_poledance");
}

public void OnConfigsExecuted()
{
    SyncWitchFromConVars();
    PrecacheConfiguredMusic();
    LoadAndArmMapSpawn();
}

public void OnMapStart()
{
    for (int i = 0; i < sizeof(g_sTileModels); i++)
    {
        if (g_sTileModels[i][0] != '\0')
        {
            PrecacheModel(g_sTileModels[i], true);
        }
    }

    for (int i = 0; i < sizeof(g_sPoleModels); i++)
    {
        PrecacheModel(g_sPoleModels[i], true);
    }

    for (int i = 0; i < sizeof(g_sWitchModels); i++)
    {
        PrecacheModel(g_sWitchModels[i], true);
    }

    PrecacheModel(SPOTLIGHT_MODEL, true);

    g_iBeamSprite = PrecacheModel(BEAM_MATERIAL, true);
    PrecacheModel(GLOW_MATERIAL, true);
    PrecacheGeneric(SMOKE_MATERIAL, true);
    PrecacheConfiguredMusic();
}

public void OnMapEnd()
{
    StopTriggerTimer();
    ResetSavedSpawnState();
    DestroyStage();
}

public void OnPluginEnd()
{
    StopTriggerTimer();
    DestroyStage();
}

public void Event_RoundStart(Event event, const char[] name, bool dontBroadcast)
{
    DestroyStage();
    CreateTimer(1.5, Timer_DelayArmSpawn, _, TIMER_FLAG_NO_MAPCHANGE);
}

public void Event_RoundEnd(Event event, const char[] name, bool dontBroadcast)
{
    StopTriggerTimer();
    g_bTriggerArmed = false;
    DestroyStage();
}

public Action Timer_DelayArmSpawn(Handle timer)
{
    LoadAndArmMapSpawn();
    return Plugin_Stop;
}

// ============================================================================
// Comandos
// ============================================================================

public Action Cmd_SpawnStage(int client, int args)
{
    if (client <= 0 || !IsClientInGame(client))
    {
        ReplyToCommand(client, "[Poledance] Use este comando dentro do jogo.");
        return Plugin_Handled;
    }

    float targetPos[3];
    if (!GetAimFloorPosition(client, targetPos))
    {
        GetClientAbsOrigin(client, targetPos);
    }

    float eyeAng[3];
    GetClientEyeAngles(client, eyeAng);

    g_vStageOrigin[0] = targetPos[0];
    g_vStageOrigin[1] = targetPos[1];
    g_vStageOrigin[2] = targetPos[2];
    g_fStageYaw = eyeAng[1];

    BuildStage();

    PrintToChat(client, "\x04[Poledance]\x01 Palco \x05%dx%d\x01 (%d quadrados) spawnado! Tile=\x03%d\x01 Pole=\x03%d (%s)\x01",
        g_iGridDim, g_iGridDim, g_iGridDim * g_iGridDim, g_iTileStyle, g_iPoleStyle + 1, g_sPoleNames[g_iPoleStyle]);
    PrintToChat(client, "\x04[Poledance]\x01 Comandos: \x03!poledance_pole <1-7>\x01, \x03!poledance_tile <0-3>\x01, \x03!poledance_grid <2|3>\x01, \x03!poledance_size <num>\x01, \x03!poledance_disco\x01, \x03!poledance_del\x01");

    return Plugin_Handled;
}

public Action Cmd_DeleteStage(int client, int args)
{
    DestroyStage();
    ReplyToCommand(client, "[Poledance] Palco e tubo removidos.");
    return Plugin_Handled;
}

public Action Cmd_SaveMapSpawn(int client, int args)
{
    if (client <= 0 || !IsClientInGame(client))
    {
        ReplyToCommand(client, "[Poledance] Use este comando dentro do jogo.");
        return Plugin_Handled;
    }

    float saveOrigin[3];
    float saveYaw;

    if (g_bStageActive)
    {
        saveOrigin[0] = g_vStageOrigin[0];
        saveOrigin[1] = g_vStageOrigin[1];
        saveOrigin[2] = g_vStageOrigin[2];
        saveYaw = g_fStageYaw;
    }
    else
    {
        if (!GetAimFloorPosition(client, saveOrigin))
        {
            GetClientAbsOrigin(client, saveOrigin);
        }

        float eyeAng[3];
        GetClientEyeAngles(client, eyeAng);
        saveYaw = eyeAng[1];
    }

    // Modo de atualizacao do trigger via argumentos opcionais:
    // 0 = preserva configuracoes de trigger ja existentes no arquivo
    // 1 = define trigger_distance (raio)
    // 2 = define trigger_size (caixa X Y Z)
    int triggerMode = 0;
    float customDist = 0.0;
    float customSize[3];

    if (args == 1)
    {
        triggerMode = 1;
        customDist = GetCmdArgFloat(1);
    }
    else if (args >= 3)
    {
        customSize[0] = GetCmdArgFloat(1);
        customSize[1] = GetCmdArgFloat(2);
        customSize[2] = GetCmdArgFloat(3);

        if (customSize[0] <= 0.0 || customSize[1] <= 0.0 || customSize[2] <= 0.0)
        {
            PrintToChat(client, "\x04[Poledance]\x01 Dimensoes invalidas para caixa. Use valores positivos: \x03!poledance_save <X> <Y> <Z>\x01");
            return Plugin_Handled;
        }
        triggerMode = 2;
    }
    else if (args == 2)
    {
        PrintToChat(client, "\x04[Poledance]\x01 Uso: \x03!poledance_save\x01, \x03!poledance_save <raio>\x01 ou \x03!poledance_save <X> <Y> <Z>\x01");
        return Plugin_Handled;
    }

    if (SaveCurrentMapSpawn(saveOrigin, saveYaw, triggerMode, customDist, customSize))
    {
        char mapName[64];
        GetCurrentMap(mapName, sizeof(mapName));
        LoadCurrentMapSpawn();

        PrintToChat(client, "\x04[Poledance]\x01 Spawn salvo para o mapa \x05%s\x01 (%.1f %.1f %.1f | Yaw %.1f)!",
            mapName, saveOrigin[0], saveOrigin[1], saveOrigin[2], saveYaw);

        if (g_bSavedHasTriggerBox)
        {
            PrintToChat(client, "\x04[Poledance]\x01 Trigger do mapa: \x05Caixa %.1f x %.1f x %.1f\x01",
                g_vSavedTriggerSize[0], g_vSavedTriggerSize[1], g_vSavedTriggerSize[2]);
        }
        else if (g_fSavedTriggerDist > 0.0)
        {
            PrintToChat(client, "\x04[Poledance]\x01 Trigger do mapa: \x05Raio %.1f units\x01", g_fSavedTriggerDist);
        }
        else
        {
            float defaultDist = (g_cvTriggerDist != null) ? g_cvTriggerDist.FloatValue : 350.0;
            PrintToChat(client, "\x04[Poledance]\x01 Trigger do mapa: \x05Padrao da ConVar (%.1f units)\x01", defaultDist);
        }
    }
    else
    {
        PrintToChat(client, "\x04[Poledance]\x01 Erro ao salvar spawn no arquivo de configuracao.");
    }

    return Plugin_Handled;
}

public Action Cmd_DeleteMapSpawn(int client, int args)
{
    char mapName[64];
    GetCurrentMap(mapName, sizeof(mapName));

    if (DeleteCurrentMapSpawn())
    {
        ResetSavedSpawnState();
        StopTriggerTimer();
        ReplyToCommand(client, "[Poledance] Spawn salvo removido do mapa %s.", mapName);
    }
    else
    {
        ReplyToCommand(client, "[Poledance] Nenhum spawn salvo encontrado para o mapa %s.", mapName);
    }

    return Plugin_Handled;
}

public Action Cmd_SetGrid(int client, int args)
{
    if (args < 1)
    {
        ReplyToCommand(client, "[Poledance] Uso: !poledance_grid <2|3> (atual: %d)", g_iGridDim);
        return Plugin_Handled;
    }

    int val = GetCmdArgInt(1);
    if (val < 2 || val > MAX_GRID_DIM)
    {
        ReplyToCommand(client, "[Poledance] Valor invalido. Use 2 (4 quadrados) ou 3 (9 quadrados).");
        return Plugin_Handled;
    }

    g_iGridDim = val;
    ReplyToCommand(client, "[Poledance] Grid definido para %dx%d (%d quadrados).", g_iGridDim, g_iGridDim, g_iGridDim * g_iGridDim);

    if (g_bStageActive)
    {
        BuildStage();
    }

    return Plugin_Handled;
}

public Action Cmd_SetTile(int client, int args)
{
    if (args < 1)
    {
        ReplyToCommand(client, "[Poledance] Uso: !poledance_tile <0..%d> (0=puro neon, 1=quadrado 40x40, 2-3=luminarias | atual: %d)", sizeof(g_sTileModels) - 1, g_iTileStyle);
        return Plugin_Handled;
    }

    int val = GetCmdArgInt(1);
    if (val < 0 || val >= sizeof(g_sTileModels))
    {
        ReplyToCommand(client, "[Poledance] Use um numero entre 0 e %d.", sizeof(g_sTileModels) - 1);
        return Plugin_Handled;
    }

    g_iTileStyle = val;
    ReplyToCommand(client, "[Poledance] Estilo de piso #%d selecionado.", val);

    if (g_bStageActive)
    {
        BuildStage();
    }

    return Plugin_Handled;
}

public Action Cmd_SetPole(int client, int args)
{
    if (args < 1)
    {
        ReplyToCommand(client, "[Poledance] Uso: !poledance_pole <1..%d> (atual: %d - %s)", sizeof(g_sPoleModels), g_iPoleStyle + 1, g_sPoleNames[g_iPoleStyle]);
        return Plugin_Handled;
    }

    int val = GetCmdArgInt(1);
    if (val < 1 || val > sizeof(g_sPoleModels))
    {
        ReplyToCommand(client, "[Poledance] Use um numero entre 1 e %d.", sizeof(g_sPoleModels));
        return Plugin_Handled;
    }

    g_iPoleStyle = val - 1;
    ReplyToCommand(client, "[Poledance] Tubo #%d: %s", val, g_sPoleNames[g_iPoleStyle]);

    if (g_bStageActive)
    {
        BuildStage();
    }

    return Plugin_Handled;
}

public Action Cmd_SetPoleZ(int client, int args)
{
    if (args < 1)
    {
        ReplyToCommand(client, "[Poledance] Uso: !poledance_pole_z <offset> (atual: %.1f)", g_fPoleCustomZ);
        return Plugin_Handled;
    }

    g_fPoleCustomZ = GetCmdArgFloat(1);
    ReplyToCommand(client, "[Poledance] Offset Z do tubo definido para %.1f.", g_fPoleCustomZ);

    if (g_bStageActive)
    {
        BuildStage();
    }

    return Plugin_Handled;
}

public Action Cmd_SetPoleRot(int client, int args)
{
    if (args < 1)
    {
        ReplyToCommand(client, "[Poledance] Uso: !poledance_pole_rot <pitch> [roll] (atual: %.1f %.1f)", g_fPoleCustomPitch, g_fPoleCustomRoll);
        return Plugin_Handled;
    }

    g_fPoleCustomPitch = GetCmdArgFloat(1);
    g_fPoleCustomRoll = (args >= 2) ? GetCmdArgFloat(2) : 0.0;
    ReplyToCommand(client, "[Poledance] Rotacao do tubo definida para Pitch=%.1f Roll=%.1f.", g_fPoleCustomPitch, g_fPoleCustomRoll);

    if (g_bStageActive)
    {
        BuildStage();
    }

    return Plugin_Handled;
}

public Action Cmd_SetSize(int client, int args)
{
    if (args < 1)
    {
        ReplyToCommand(client, "[Poledance] Uso: !poledance_size <units> (atual: %.1f)", g_fTileSize);
        return Plugin_Handled;
    }

    float val = GetCmdArgFloat(1);
    if (val < 16.0 || val > 128.0)
    {
        ReplyToCommand(client, "[Poledance] Use um valor entre 16.0 e 128.0.");
        return Plugin_Handled;
    }

    g_fTileSize = val;
    ReplyToCommand(client, "[Poledance] Tamanho do quadrado definido para %.1f units.", g_fTileSize);

    if (g_bStageActive)
    {
        BuildStage();
    }

    return Plugin_Handled;
}

public Action Cmd_ToggleDisco(int client, int args)
{
    g_bDiscoAnimate = !g_bDiscoAnimate;
    ReplyToCommand(client, "[Poledance] Animacao de cores da pista: %s", g_bDiscoAnimate ? "LIGADA" : "PAUSADA");
    return Plugin_Handled;
}

public Action Cmd_SetSmoke(int client, int args)
{
    if (args < 1)
    {
        g_iSmokeAlpha = (g_iSmokeAlpha > 0) ? 0 : 128;
    }
    else
    {
        int val = GetCmdArgInt(1);
        if (val < 0) val = 0;
        if (val > 255) val = 255;
        g_iSmokeAlpha = val;
    }

    ReplyToCommand(client, "[Poledance] Fumaca baixa: alpha=%d (~%d%% opacidade).", g_iSmokeAlpha, RoundToNearest((float(g_iSmokeAlpha) / 255.0) * 100.0));

    if (g_bStageActive)
    {
        BuildStage();
    }

    return Plugin_Handled;
}

public Action Cmd_ToggleMusic(int client, int args)
{
    bool newState = !g_cvMusicEnable.BoolValue;
    g_cvMusicEnable.BoolValue = newState;
    ReplyToCommand(client, "[Poledance] Musica ambiente 3D: %s", newState ? "LIGADA" : "DESLIGADA");
    return Plugin_Handled;
}

public Action Cmd_ToggleSpots(int client, int args)
{
    bool newState = !g_cvSpotsEnable.BoolValue;
    g_cvSpotsEnable.BoolValue = newState;
    ReplyToCommand(client, "[Poledance] Spots de luz do topo: %s", newState ? "LIGADOS" : "DESLIGADOS");
    return Plugin_Handled;
}

public Action Cmd_SetSpotSkin(int client, int args)
{
    if (args < 1)
    {
        g_iSpotSkin = (g_iSpotSkin == 0) ? 1 : 0;
    }
    else
    {
        g_iSpotSkin = GetCmdArgInt(1);
        if (g_iSpotSkin < 0) g_iSpotSkin = 0;
    }

    for (int i = 0; i < NUM_SPOTS; i++)
    {
        int ent = EntRefToEntIndex(g_iSpotPropRefs[i]);
        if (ent != INVALID_ENT_REFERENCE && IsValidEntity(ent))
        {
            SetEntProp(ent, Prop_Send, "m_nSkin", g_iSpotSkin);
        }
    }

    ReplyToCommand(client, "[Poledance] Skin dos holofotes definida para: %d", g_iSpotSkin);
    return Plugin_Handled;
}

public void OnSpotsConVarChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
    if (!g_bStageActive)
    {
        return;
    }

    DestroyTopSpots();
    if (g_cvSpotsEnable.BoolValue)
    {
        CreateTopSpots();
    }
}

public void OnFloorConVarChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
    if (!g_bStageActive)
    {
        return;
    }

    for (int i = 0; i < g_iTileCount; i++)
    {
        int colorIdx = (i + g_iColorStep) % NUM_DISCO_COLORS;
        UpdateSingleTileEntities(i, colorIdx);
    }
}

public Action Cmd_SetWitchAnim(int client, int args)
{
    int witchEnt = EntRefToEntIndex(g_iWitchPropRef);
    int currentSeq = (witchEnt != INVALID_ENT_REFERENCE && IsValidEntity(witchEnt))
        ? GetEntProp(witchEnt, Prop_Send, "m_nSequence")
        : (g_iWitchSequence >= 0 ? g_iWitchSequence : 0);

    if (args < 1)
    {
        ReplyToCommand(client, "[Poledance] Animacao atual da Witch: m_nSequence = %d. Use !poledance_anim <num|+|-|nome>", currentSeq);
        return Plugin_Handled;
    }

    char arg[64];
    GetCmdArg(1, arg, sizeof(arg));
    TrimString(arg);

    if (StrEqual(arg, "+") || StrEqual(arg, "next", false))
    {
        g_cvWitchSeq.IntValue = currentSeq + 1;
        ReplyToCommand(client, "[Poledance] Witch animacao -> m_nSequence = %d", g_iWitchSequence);
    }
    else if (StrEqual(arg, "-") || StrEqual(arg, "prev", false))
    {
        g_cvWitchSeq.IntValue = (currentSeq > 0) ? (currentSeq - 1) : 0;
        ReplyToCommand(client, "[Poledance] Witch animacao -> m_nSequence = %d", g_iWitchSequence);
    }
    else if (IsCharNumeric(arg[0]))
    {
        int seqVal = StringToInt(arg);
        if (seqVal < 0) seqVal = 0;
        g_cvWitchSeq.IntValue = seqVal;
        ReplyToCommand(client, "[Poledance] Witch animacao -> m_nSequence = %d", g_iWitchSequence);
    }
    else
    {
        if (witchEnt != INVALID_ENT_REFERENCE && IsValidEntity(witchEnt))
        {
            SetVariantString(arg);
            AcceptEntityInput(witchEnt, "SetAnimation");
            int seqVal = GetEntProp(witchEnt, Prop_Send, "m_nSequence");
            g_cvWitchSeq.IntValue = seqVal;
            ReplyToCommand(client, "[Poledance] SetAnimation '%s' -> m_nSequence = %d", arg, g_iWitchSequence);
        }
        else
        {
            ReplyToCommand(client, "[Poledance] Spawne o palco primeiro com !poledance.");
        }
    }

    return Plugin_Handled;
}

public Action Cmd_SetAnimSpeed(int client, int args)
{
    if (args < 1)
    {
        ReplyToCommand(client, "[Poledance] Uso: !poledance_anim_speed <valor> (atual: %.2f)", g_fWitchAnimRate);
        return Plugin_Handled;
    }

    g_cvWitchRate.FloatValue = GetCmdArgFloat(1);
    ReplyToCommand(client, "[Poledance] Velocidade da animacao da Witch: %.2f", g_fWitchAnimRate);
    return Plugin_Handled;
}

public Action Cmd_ToggleWitchMdl(int client, int args)
{
    g_cvWitchModel.IntValue = (g_iWitchModelIdx + 1) % sizeof(g_sWitchModels);
    ReplyToCommand(client, "[Poledance] Modelo da Witch: %s", (g_iWitchModelIdx == 0) ? "Normal" : "Noiva (witch_bride)");
    return Plugin_Handled;
}

public Action Cmd_SetWitchDist(int client, int args)
{
    if (args < 1)
    {
        ReplyToCommand(client, "[Poledance] Uso: !poledance_witch_dist <units> (atual: %.1f)", g_fWitchRadius);
        return Plugin_Handled;
    }

    g_cvWitchDist.FloatValue = GetCmdArgFloat(1);
    ReplyToCommand(client, "[Poledance] Distancia da Witch ao poste: %.1f units.", g_fWitchRadius);
    return Plugin_Handled;
}

public Action Cmd_SetWitchSide(int client, int args)
{
    if (args < 1)
    {
        ReplyToCommand(client, "[Poledance] Uso: !poledance_witch_side <units> (atual: %.1f)", g_fWitchSideOffset);
        return Plugin_Handled;
    }

    g_cvWitchSide.FloatValue = GetCmdArgFloat(1);
    ReplyToCommand(client, "[Poledance] Deslocamento lateral da Witch: %.1f units.", g_fWitchSideOffset);
    return Plugin_Handled;
}

public Action Cmd_SetWitchZ(int client, int args)
{
    if (args < 1)
    {
        ReplyToCommand(client, "[Poledance] Uso: !poledance_witch_z <alturaBase> [sobeDesce] (atual: %.1f / %.1f)", g_fWitchBaseZ, g_fWitchBobAmp);
        return Plugin_Handled;
    }

    g_cvWitchZ.FloatValue = GetCmdArgFloat(1);
    if (args >= 2)
    {
        g_cvWitchBob.FloatValue = GetCmdArgFloat(2);
    }

    ReplyToCommand(client, "[Poledance] Witch altura=%.1f sobe-desce=%.1f.", g_fWitchBaseZ, g_fWitchBobAmp);
    return Plugin_Handled;
}

public Action Cmd_SetWitchSpeed(int client, int args)
{
    if (args < 1)
    {
        ReplyToCommand(client, "[Poledance] Uso: !poledance_witch_speed <graus/s> (atual: %.1f)", g_fWitchOrbitSpeed);
        return Plugin_Handled;
    }

    g_cvWitchSpeed.FloatValue = GetCmdArgFloat(1);
    ReplyToCommand(client, "[Poledance] Velocidade de giro da Witch: %.1f graus/s.", g_fWitchOrbitSpeed);
    return Plugin_Handled;
}

public Action Cmd_SetWitchYaw(int client, int args)
{
    if (args < 1)
    {
        ReplyToCommand(client, "[Poledance] Uso: !poledance_witch_yaw <graus> (180=frente pro poste, 0=costas, 90=lado | atual: %.1f)", g_fWitchYawOffset);
        return Plugin_Handled;
    }

    g_cvWitchYaw.FloatValue = GetCmdArgFloat(1);
    ReplyToCommand(client, "[Poledance] Orientacao Yaw da Witch: %.1f graus.", g_fWitchYawOffset);
    return Plugin_Handled;
}

public Action Cmd_SetWitchRot(int client, int args)
{
    if (args < 1)
    {
        ReplyToCommand(client, "[Poledance] Uso: !poledance_witch_rot <pitch> [roll] (atual: %.1f %.1f)", g_fWitchPitch, g_fWitchRoll);
        return Plugin_Handled;
    }

    g_cvWitchPitch.FloatValue = GetCmdArgFloat(1);
    g_cvWitchRoll.FloatValue = (args >= 2) ? GetCmdArgFloat(2) : 0.0;
    ReplyToCommand(client, "[Poledance] Inclinacao da Witch: Pitch=%.1f Roll=%.1f.", g_fWitchPitch, g_fWitchRoll);
    return Plugin_Handled;
}

public void SyncWitchFromConVars()
{
    g_iWitchModelIdx   = g_cvWitchModel.IntValue;
    g_iWitchSequence   = g_cvWitchSeq.IntValue;
    g_fWitchCycle      = g_cvWitchCycle.FloatValue;
    g_fWitchAnimRate   = g_cvWitchRate.FloatValue;
    g_fWitchRadius     = g_cvWitchDist.FloatValue;
    g_fWitchSideOffset = g_cvWitchSide.FloatValue;
    g_fWitchBaseZ      = g_cvWitchZ.FloatValue;
    g_fWitchBobAmp     = g_cvWitchBob.FloatValue;
    g_fWitchOrbitSpeed = g_cvWitchSpeed.FloatValue;
    g_fWitchYawOffset  = g_cvWitchYaw.FloatValue;
    g_fWitchPitch      = g_cvWitchPitch.FloatValue;
    g_fWitchRoll       = g_cvWitchRoll.FloatValue;
}

public void OnWitchConVarChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
    SyncWitchFromConVars();

    if (!g_bStageActive)
    {
        return;
    }

    if (convar == g_cvWitchModel)
    {
        SafeKillRef(g_iWitchPropRef);
        int witchEnt = CreateWitchProp();
        if (witchEnt != -1)
        {
            g_iWitchPropRef = EntIndexToEntRef(witchEnt);
        }
        return;
    }

    int witchEnt = EntRefToEntIndex(g_iWitchPropRef);
    if (witchEnt != INVALID_ENT_REFERENCE && IsValidEntity(witchEnt))
    {
        if (convar == g_cvWitchSeq || convar == g_cvWitchCycle)
        {
            ApplyWitchAnimation(witchEnt);
        }
        else if (convar == g_cvWitchRate)
        {
            SetEntPropFloat(witchEnt, Prop_Send, "m_flPlaybackRate", g_fWitchAnimRate);
        }
    }
}

public Action Cmd_WitchInfo(int client, int args)
{
    PrintWitchCalibration(client);
    return Plugin_Handled;
}

public Action Cmd_WitchMenu(int client, int args)
{
    if (client <= 0 || !IsClientInGame(client))
    {
        ReplyToCommand(client, "[Poledance] Use este comando dentro do jogo.");
        return Plugin_Handled;
    }

    ShowWitchMenu(client, 0);
    return Plugin_Handled;
}

void PrintWitchCalibration(int client)
{
    char msg[256];
    Format(msg, sizeof(msg), "[Poledance] Seq=%d | Cycle=%.2f | Rate=%.2f | Dist(X)=%.1f | Side(Y)=%.1f | Z=%.1f | Bob=%.1f | Yaw=%.1f | Pitch=%.1f | Roll=%.1f | Speed=%.1f",
        g_iWitchSequence, g_fWitchCycle, g_fWitchAnimRate, g_fWitchRadius, g_fWitchSideOffset,
        g_fWitchBaseZ, g_fWitchBobAmp, g_fWitchYawOffset, g_fWitchPitch, g_fWitchRoll, g_fWitchOrbitSpeed);

    if (client > 0 && IsClientInGame(client))
    {
        PrintToChat(client, "\x04%s", msg);
        PrintToConsole(client, "%s", msg);
    }
    else
    {
        ReplyToCommand(client, "%s", msg);
    }
}

void ShowWitchMenu(int client, int firstItem)
{
    Menu menu = new Menu(MenuHandler_WitchPos);
    menu.SetTitle("Calibrar Witch (Passo: %.1f)\nX(Dist): %.1f | Y(Side): %.1f | Z: %.1f\nYaw: %.1f | Pitch: %.1f | Roll: %.1f",
        g_fMenuStep, g_fWitchRadius, g_fWitchSideOffset, g_fWitchBaseZ,
        g_fWitchYawOffset, g_fWitchPitch, g_fWitchRoll);

    char buf[64];
    float angStep = g_fMenuStep * 2.0;

    // Pagina 1: X, Y, Z + Passo
    Format(buf, sizeof(buf), "X (Dist) +%.1f", g_fMenuStep);
    menu.AddItem("x+", buf);
    Format(buf, sizeof(buf), "X (Dist) -%.1f", g_fMenuStep);
    menu.AddItem("x-", buf);
    Format(buf, sizeof(buf), "Y (Side) +%.1f", g_fMenuStep);
    menu.AddItem("y+", buf);
    Format(buf, sizeof(buf), "Y (Side) -%.1f", g_fMenuStep);
    menu.AddItem("y-", buf);
    Format(buf, sizeof(buf), "Z (Altura) +%.1f", g_fMenuStep);
    menu.AddItem("z+", buf);
    Format(buf, sizeof(buf), "Z (Altura) -%.1f", g_fMenuStep);
    menu.AddItem("z-", buf);
    Format(buf, sizeof(buf), "Mudar Passo (atual: %.1f)", g_fMenuStep);
    menu.AddItem("step", buf);

    // Pagina 2: Pitch, Roll, Yaw + Pausar Giro
    Format(buf, sizeof(buf), "Pitch +%.1f (inclina frente)", angStep);
    menu.AddItem("p+", buf);
    Format(buf, sizeof(buf), "Pitch -%.1f (inclina tras)", angStep);
    menu.AddItem("p-", buf);
    Format(buf, sizeof(buf), "Roll +%.1f (inclina dir)", angStep);
    menu.AddItem("r+", buf);
    Format(buf, sizeof(buf), "Roll -%.1f (inclina esq)", angStep);
    menu.AddItem("r-", buf);
    Format(buf, sizeof(buf), "Yaw +%.1f (girar corpo)", angStep);
    menu.AddItem("w+", buf);
    Format(buf, sizeof(buf), "Yaw -%.1f (girar corpo)", angStep);
    menu.AddItem("w-", buf);
    Format(buf, sizeof(buf), "%s Giro/Bob", g_bWitchPaused ? "Retomar" : "Pausar");
    menu.AddItem("pause", buf);

    // Pagina 3: Animacao, Frame, Modelo e Mostrar Valores
    Format(buf, sizeof(buf), "Animacao + (atual: %d)", g_iWitchSequence);
    menu.AddItem("a+", buf);
    Format(buf, sizeof(buf), "Animacao - (atual: %d)", g_iWitchSequence);
    menu.AddItem("a-", buf);
    Format(buf, sizeof(buf), "Frame +0.05 (atual: %.2f)", g_fWitchCycle);
    menu.AddItem("c+", buf);
    Format(buf, sizeof(buf), "Frame -0.05 (atual: %.2f)", g_fWitchCycle);
    menu.AddItem("c-", buf);
    Format(buf, sizeof(buf), "Modelo: %s", (g_iWitchModelIdx == 0) ? "Normal" : "Noiva");
    menu.AddItem("mdl", buf);
    menu.AddItem("info", "Imprimir Valores (Chat + Console)");

    menu.ExitButton = true;
    menu.DisplayAt(client, firstItem, MENU_TIME_FOREVER);
}

public int MenuHandler_WitchPos(Menu menu, MenuAction action, int client, int param2)
{
    if (action == MenuAction_End)
    {
        delete menu;
        return 0;
    }

    if (action != MenuAction_Select)
    {
        return 0;
    }

    char info[16];
    menu.GetItem(param2, info, sizeof(info));
    int pagePos = GetMenuSelectionPosition();
    float angStep = g_fMenuStep * 2.0;

    if (StrEqual(info, "x+"))
    {
        g_cvWitchDist.FloatValue = g_fWitchRadius + g_fMenuStep;
    }
    else if (StrEqual(info, "x-"))
    {
        g_cvWitchDist.FloatValue = g_fWitchRadius - g_fMenuStep;
    }
    else if (StrEqual(info, "y+"))
    {
        g_cvWitchSide.FloatValue = g_fWitchSideOffset + g_fMenuStep;
    }
    else if (StrEqual(info, "y-"))
    {
        g_cvWitchSide.FloatValue = g_fWitchSideOffset - g_fMenuStep;
    }
    else if (StrEqual(info, "z+"))
    {
        g_cvWitchZ.FloatValue = g_fWitchBaseZ + g_fMenuStep;
    }
    else if (StrEqual(info, "z-"))
    {
        g_cvWitchZ.FloatValue = g_fWitchBaseZ - g_fMenuStep;
    }
    else if (StrEqual(info, "step"))
    {
        if (g_fMenuStep < 0.9) g_fMenuStep = 1.0;
        else if (g_fMenuStep < 1.9) g_fMenuStep = 2.0;
        else if (g_fMenuStep < 4.9) g_fMenuStep = 5.0;
        else g_fMenuStep = 0.5;
    }
    else if (StrEqual(info, "p+"))
    {
        g_cvWitchPitch.FloatValue = g_fWitchPitch + angStep;
    }
    else if (StrEqual(info, "p-"))
    {
        g_cvWitchPitch.FloatValue = g_fWitchPitch - angStep;
    }
    else if (StrEqual(info, "r+"))
    {
        g_cvWitchRoll.FloatValue = g_fWitchRoll + angStep;
    }
    else if (StrEqual(info, "r-"))
    {
        g_cvWitchRoll.FloatValue = g_fWitchRoll - angStep;
    }
    else if (StrEqual(info, "w+"))
    {
        g_cvWitchYaw.FloatValue = g_fWitchYawOffset + angStep;
    }
    else if (StrEqual(info, "w-"))
    {
        g_cvWitchYaw.FloatValue = g_fWitchYawOffset - angStep;
    }
    else if (StrEqual(info, "pause"))
    {
        if (!g_bWitchPaused)
        {
            g_fSavedSpeed = (g_fWitchOrbitSpeed != 0.0) ? g_fWitchOrbitSpeed : -48.0;
            g_fSavedBob = (g_fWitchBobAmp != 0.0) ? g_fWitchBobAmp : 5.0;
            g_cvWitchSpeed.FloatValue = 0.0;
            g_cvWitchBob.FloatValue = 0.0;
            g_bWitchPaused = true;
        }
        else
        {
            g_cvWitchSpeed.FloatValue = g_fSavedSpeed;
            g_cvWitchBob.FloatValue = g_fSavedBob;
            g_bWitchPaused = false;
        }
    }
    else if (StrEqual(info, "a+"))
    {
        g_cvWitchSeq.IntValue = g_iWitchSequence + 1;
    }
    else if (StrEqual(info, "a-"))
    {
        g_cvWitchSeq.IntValue = (g_iWitchSequence > 0) ? (g_iWitchSequence - 1) : 0;
    }
    else if (StrEqual(info, "c+"))
    {
        float nextCycle = g_fWitchCycle + 0.05;
        if (nextCycle > 1.0) nextCycle = 1.0;
        g_cvWitchCycle.FloatValue = nextCycle;
    }
    else if (StrEqual(info, "c-"))
    {
        float prevCycle = g_fWitchCycle - 0.05;
        if (prevCycle < 0.0) prevCycle = 0.0;
        g_cvWitchCycle.FloatValue = prevCycle;
    }
    else if (StrEqual(info, "mdl"))
    {
        g_cvWitchModel.IntValue = (g_iWitchModelIdx + 1) % sizeof(g_sWitchModels);
    }
    else if (StrEqual(info, "info"))
    {
        PrintWitchCalibration(client);
    }

    ShowWitchMenu(client, pagePos);
    return 0;
}

public void OnMusicConVarChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
    PrecacheConfiguredMusic();

    if (g_bStageActive)
    {
        StopStageMusic();
        StartStageMusic();
    }
}

// ============================================================================
// Construcao e destruicao do cenario
// ============================================================================

void BuildStage()
{
    DestroyStage();

    g_bStageActive = true;
    g_iTileCount = 0;
    g_iDrawCursor = 0;

    float yawRad = DegToRad(g_fStageYaw);
    float cosY = Cosine(yawRad);
    float sinY = Sine(yawRad);

    float halfSpan = (float(g_iGridDim) - 1.0) * 0.5;

    for (int row = 0; row < g_iGridDim; row++)
    {
        for (int col = 0; col < g_iGridDim; col++)
        {
            if (g_iTileCount >= MAX_TILES)
            {
                break;
            }

            float localX = (float(row) - halfSpan) * g_fTileSize;
            float localY = (float(col) - halfSpan) * g_fTileSize;

            float worldPos[3];
            LocalToWorld2D(g_vStageOrigin, cosY, sinY, localX, localY, 0.0, worldPos);

            g_vTileCenters[g_iTileCount][0] = worldPos[0];
            g_vTileCenters[g_iTileCount][1] = worldPos[1];
            g_vTileCenters[g_iTileCount][2] = worldPos[2];

            int colorIdx = (g_iTileCount + g_iColorStep) % NUM_DISCO_COLORS;
            int floorAlpha = (g_cvFloorAlpha != null) ? g_cvFloorAlpha.IntValue : 64;

            // 1) Prop opcional do piso (estilo 0 = puro neon sem prop redondo no meio)
            if (g_sTileModels[g_iTileStyle][0] != '\0')
            {
                float propPos[3];
                propPos[0] = worldPos[0];
                propPos[1] = worldPos[1];
                propPos[2] = worldPos[2] + g_fTileZOffset[g_iTileStyle];

                float propAng[3];
                propAng[0] = 0.0;
                propAng[1] = g_fStageYaw;
                propAng[2] = g_fTileRollOffset[g_iTileStyle];

                int tileEnt = CreateStageProp(g_sTileModels[g_iTileStyle], propPos, propAng, false);
                if (tileEnt != -1)
                {
                    SetEntityRenderMode(tileEnt, RENDER_TRANSCOLOR);
                    SetEntityRenderColor(tileEnt,
                        g_iDiscoColors[colorIdx][0],
                        g_iDiscoColors[colorIdx][1],
                        g_iDiscoColors[colorIdx][2],
                        floorAlpha);
                    g_iTilePropRefs[g_iTileCount] = EntIndexToEntRef(tileEnt);
                }
            }

            // 2) Glow central de cada quadrado
            float glowPos[3];
            glowPos[0] = worldPos[0];
            glowPos[1] = worldPos[1];
            glowPos[2] = worldPos[2] + 4.0;

            int glowEnt = CreateTileGlow(glowPos,
                g_iDiscoColors[colorIdx][0],
                g_iDiscoColors[colorIdx][1],
                g_iDiscoColors[colorIdx][2],
                floorAlpha);
            if (glowEnt != -1)
            {
                g_iTileGlowRefs[g_iTileCount] = EntIndexToEntRef(glowEnt);
            }

            g_iTileCount++;
        }
    }

    // 3) Tubo reto central (Poledance)
    float polePos[3];
    polePos[0] = g_vStageOrigin[0];
    polePos[1] = g_vStageOrigin[1];
    polePos[2] = g_vStageOrigin[2] + g_fPoleZOffset[g_iPoleStyle] + g_fPoleCustomZ;

    float poleAng[3];
    poleAng[0] = g_fPoleCustomPitch;
    poleAng[1] = g_fStageYaw;
    poleAng[2] = g_fPoleCustomRoll;

    int poleEnt = CreateStageProp(g_sPoleModels[g_iPoleStyle], polePos, poleAng, true);
    if (poleEnt != -1)
    {
        g_iPolePropRef = EntIndexToEntRef(poleEnt);
    }

    // 4) Luz dinamica central iluminando o piso e o tubo
    float lightPos[3];
    lightPos[0] = g_vStageOrigin[0];
    lightPos[1] = g_vStageOrigin[1];
    lightPos[2] = g_vStageOrigin[2] + 52.0;

    int lightEnt = CreateDiscoLight(lightPos,
        g_iDiscoColors[0][0],
        g_iDiscoColors[0][1],
        g_iDiscoColors[0][2]);
    if (lightEnt != -1)
    {
        g_iCenterLightRef = EntIndexToEntRef(lightEnt);
    }

    // 5) Fumaca baixa colorida (efeito gelo seco / boate)
    if (g_iSmokeAlpha > 0)
    {
        float smokePos[3];
        smokePos[0] = g_vStageOrigin[0];
        smokePos[1] = g_vStageOrigin[1];
        smokePos[2] = g_vStageOrigin[2] + 3.0;

        int smokeEnt = CreateLowSmoke(smokePos,
            g_iDiscoColors[0][0],
            g_iDiscoColors[0][1],
            g_iDiscoColors[0][2],
            g_iSmokeAlpha);
        if (smokeEnt != -1)
        {
            g_iSmokeRef = EntIndexToEntRef(smokeEnt);
        }
    }

    // 6) Witch girando lentamente no poste
    int witchEnt = CreateWitchProp();
    if (witchEnt != -1)
    {
        g_iWitchPropRef = EntIndexToEntRef(witchEnt);
    }
    g_fLastFrameTime = GetGameTime();

    // 7) Spots de luz coloridos do topo varrendo o palco lentamente
    if (g_cvSpotsEnable != null && g_cvSpotsEnable.BoolValue)
    {
        CreateTopSpots();
    }

    // 8) Musica ambiente 3D em loop
    StartStageMusic();

    // Timer rapido (0.08s) que desenha 1 quadrado por tick (8 TE <= 32 limite do Source)
    g_hStageTimer = CreateTimer(0.08, Timer_UpdateStage, _, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);
}

void DestroyStage()
{
    // Para a musica ANTES de remover a entidade do tubo
    StopStageMusic();
    DestroyTopSpots();

    if (g_hStageTimer != null)
    {
        KillTimer(g_hStageTimer);
        g_hStageTimer = null;
    }

    for (int i = 0; i < MAX_TILES; i++)
    {
        SafeKillRef(g_iTilePropRefs[i]);
        SafeKillRef(g_iTileGlowRefs[i]);
    }

    SafeKillRef(g_iPolePropRef);
    SafeKillRef(g_iCenterLightRef);
    SafeKillRef(g_iSmokeRef);
    SafeKillRef(g_iWitchPropRef);

    g_iTileCount = 0;
    g_iDrawCursor = 0;
    g_bStageActive = false;
}

void ResetEntityRefs()
{
    for (int i = 0; i < MAX_TILES; i++)
    {
        g_iTilePropRefs[i] = INVALID_ENT_REFERENCE;
        g_iTileGlowRefs[i] = INVALID_ENT_REFERENCE;
    }

    g_iPolePropRef = INVALID_ENT_REFERENCE;
    g_iCenterLightRef = INVALID_ENT_REFERENCE;
    g_iSmokeRef = INVALID_ENT_REFERENCE;
    g_iWitchPropRef = INVALID_ENT_REFERENCE;

    for (int i = 0; i < NUM_SPOTS; i++)
    {
        g_iSpotRefs[i] = INVALID_ENT_REFERENCE;
        g_iSpotPropRefs[i] = INVALID_ENT_REFERENCE;
    }
}

// ============================================================================
// Movimento suave da Witch girando ao redor do poste (OnGameFrame)
// ============================================================================

public void OnGameFrame()
{
    if (!g_bStageActive || g_iWitchPropRef == INVALID_ENT_REFERENCE)
    {
        return;
    }

    int witchEnt = EntRefToEntIndex(g_iWitchPropRef);
    if (witchEnt == INVALID_ENT_REFERENCE || !IsValidEntity(witchEnt))
    {
        return;
    }

    float now = GetGameTime();
    float dt = now - g_fLastFrameTime;
    g_fLastFrameTime = now;

    if (dt <= 0.0 || dt > 0.1)
    {
        dt = 0.033;
    }

    g_fWitchOrbitAngle += g_fWitchOrbitSpeed * dt;
    if (g_fWitchOrbitAngle >= 360.0)
    {
        g_fWitchOrbitAngle -= 360.0;
    }
    else if (g_fWitchOrbitAngle < 0.0)
    {
        g_fWitchOrbitAngle += 360.0;
    }

    g_fWitchBobPhase += 1.6 * dt;
    if (g_fWitchBobPhase >= 6.2831853)
    {
        g_fWitchBobPhase -= 6.2831853;
    }

    float rad = DegToRad(g_fWitchOrbitAngle);
    float cosA = Cosine(rad);
    float sinA = Sine(rad);

    float pos[3];
    // Vetor radial (cosA, sinA) * raio + vetor tangencial (-sinA, cosA) * sideOffset
    pos[0] = g_vStageOrigin[0] + (cosA * g_fWitchRadius) - (sinA * g_fWitchSideOffset);
    pos[1] = g_vStageOrigin[1] + (sinA * g_fWitchRadius) + (cosA * g_fWitchSideOffset);
    pos[2] = g_vStageOrigin[2] + g_fWitchBaseZ + Sine(g_fWitchBobPhase) * g_fWitchBobAmp;

    float ang[3];
    ang[0] = g_fWitchPitch;
    ang[1] = g_fWitchOrbitAngle + g_fWitchYawOffset;
    ang[2] = g_fWitchRoll;

    TeleportEntity(witchEnt, pos, ang, NULL_VECTOR);

    // Quando rate == 0.0, mantem o frame exato travado (evita reset do cliente/servidor)
    if (g_fWitchAnimRate == 0.0)
    {
        SetEntPropFloat(witchEnt, Prop_Send, "m_flCycle", g_fWitchCycle);
        SetEntPropFloat(witchEnt, Prop_Send, "m_flPlaybackRate", 0.0);
    }
}

int CreateWitchProp()
{
    int ent = CreateEntityByName("prop_dynamic_override");
    if (ent == -1)
    {
        return -1;
    }

    DispatchKeyValue(ent, "model", g_sWitchModels[g_iWitchModelIdx]);
    DispatchKeyValue(ent, "solid", "0");
    DispatchKeyValue(ent, "disableshadows", "0");
    DispatchKeyValue(ent, "DefaultAnim", "Ladder_Ascend");

    if (!DispatchSpawn(ent))
    {
        RemoveEntity(ent);
        return -1;
    }

    float rad = DegToRad(g_fWitchOrbitAngle);
    float cosA = Cosine(rad);
    float sinA = Sine(rad);

    float pos[3];
    pos[0] = g_vStageOrigin[0] + (cosA * g_fWitchRadius) - (sinA * g_fWitchSideOffset);
    pos[1] = g_vStageOrigin[1] + (sinA * g_fWitchRadius) + (cosA * g_fWitchSideOffset);
    pos[2] = g_vStageOrigin[2] + g_fWitchBaseZ;

    float ang[3];
    ang[0] = g_fWitchPitch;
    ang[1] = g_fWitchOrbitAngle + g_fWitchYawOffset;
    ang[2] = g_fWitchRoll;

    TeleportEntity(ent, pos, ang, NULL_VECTOR);
    ApplyWitchAnimation(ent);

    return ent;
}

void ApplyWitchAnimation(int witchEnt)
{
    if (witchEnt == INVALID_ENT_REFERENCE || !IsValidEntity(witchEnt))
    {
        return;
    }

    if (g_iWitchSequence >= 0)
    {
        SetEntProp(witchEnt, Prop_Send, "m_nSequence", g_iWitchSequence);
        SetEntPropFloat(witchEnt, Prop_Send, "m_flCycle", g_fWitchCycle);
        SetEntPropFloat(witchEnt, Prop_Send, "m_flPlaybackRate", g_fWitchAnimRate);
        return;
    }

    // Tenta animacoes que combinam bem com agarrar/dancar no poste
    static const char sTryAnims[][] =
    {
        "Ladder_Ascend",
        "Idle_Agitated",
        "Idle_Sitting",
        "Wander"
    };

    for (int i = 0; i < sizeof(sTryAnims); i++)
    {
        SetVariantString(sTryAnims[i]);
        AcceptEntityInput(witchEnt, "SetAnimation");

        int seq = GetEntProp(witchEnt, Prop_Send, "m_nSequence");
        if (seq > 0)
        {
            g_iWitchSequence = seq;
            SetEntPropFloat(witchEnt, Prop_Send, "m_flPlaybackRate", g_fWitchAnimRate);
            return;
        }
    }

    // Fallback seguro caso nenhum nome acima bata exatamente
    g_iWitchSequence = 4;
    SetEntProp(witchEnt, Prop_Send, "m_nSequence", g_iWitchSequence);
    SetEntPropFloat(witchEnt, Prop_Send, "m_flPlaybackRate", g_fWitchAnimRate);
}

// ============================================================================
// Timer escalonado: percorre os quadrados da extremidade em sequencia horaria
// ============================================================================

public Action Timer_UpdateStage(Handle timer)
{
    if (!g_bStageActive || g_iTileCount <= 0)
    {
        g_hStageTimer = null;
        return Plugin_Stop;
    }

    int ringLen = (g_iGridDim == 3) ? 8 : 4;
    int ringPos = g_iDrawCursor % ringLen;
    int tileIdx = (g_iGridDim == 3) ? g_iRingOrder3x3[ringPos] : g_iRingOrder2x2[ringPos];

    // Cor acompanhando a sequencia horaria pela extremidade
    int colorIdx = (ringPos - g_iColorStep) % NUM_DISCO_COLORS;
    if (colorIdx < 0)
    {
        colorIdx += NUM_DISCO_COLORS;
    }

    // Duracao um pouco maior que 1 volta completa (8 * 0.08s = 0.64s) para manter todos acesos
    // enquanto a onda de cor/brilho percorre a borda em sequencia
    float ringLife = (g_iGridDim == 3) ? 0.85 : 0.55;
    DrawSingleTileVertices(tileIdx, colorIdx, ringLife, true);
    UpdateSingleTileEntities(tileIdx, colorIdx);

    // No grid 3x3, mantem o quadrado central (indice 4, base do tubo) aceso a cada meia volta
    // (12 + 12 = 24 TE <= 32 limite do Source Engine)
    if (g_iGridDim == 3 && (ringPos == 0 || ringPos == 4))
    {
        int centerColor = g_iColorStep % NUM_DISCO_COLORS;
        DrawSingleTileVertices(4, centerColor, 0.70, false);
        UpdateSingleTileEntities(4, centerColor);
    }

    // Luz dinamica central e fumaca baixa acompanham a cor da onda atual
    UpdateCenterLightColor(colorIdx);
    UpdateSmokeColor(colorIdx);

    g_iDrawCursor++;
    if (g_iDrawCursor >= ringLen)
    {
        g_iDrawCursor = 0;

        if (g_bDiscoAnimate)
        {
            g_iColorStep = (g_iColorStep + 1) % NUM_DISCO_COLORS;
        }
    }

    return Plugin_Continue;
}

void UpdateSingleTileEntities(int idx, int colorIdx)
{
    int r = g_iDiscoColors[colorIdx][0];
    int g = g_iDiscoColors[colorIdx][1];
    int b = g_iDiscoColors[colorIdx][2];
    int floorAlpha = (g_cvFloorAlpha != null) ? g_cvFloorAlpha.IntValue : 64;

    int tileEnt = EntRefToEntIndex(g_iTilePropRefs[idx]);
    if (tileEnt != INVALID_ENT_REFERENCE && IsValidEntity(tileEnt))
    {
        SetEntityRenderColor(tileEnt, r, g, b, floorAlpha);
    }

    int glowEnt = EntRefToEntIndex(g_iTileGlowRefs[idx]);
    if (glowEnt != INVALID_ENT_REFERENCE && IsValidEntity(glowEnt))
    {
        SetEntityRenderColor(glowEnt, r, g, b, floorAlpha);
    }
}

void UpdateCenterLightColor(int colorIdx)
{
    int lightEnt = EntRefToEntIndex(g_iCenterLightRef);
    if (lightEnt != INVALID_ENT_REFERENCE && IsValidEntity(lightEnt))
    {
        char colorStr[32];
        Format(colorStr, sizeof(colorStr), "%d %d %d",
            g_iDiscoColors[colorIdx][0], g_iDiscoColors[colorIdx][1], g_iDiscoColors[colorIdx][2]);
        SetVariantString(colorStr);
        AcceptEntityInput(lightEnt, "Color");
    }
}

void UpdateSmokeColor(int colorIdx)
{
    int smokeEnt = EntRefToEntIndex(g_iSmokeRef);
    if (smokeEnt != INVALID_ENT_REFERENCE && IsValidEntity(smokeEnt))
    {
        int r = g_iDiscoColors[colorIdx][0];
        int g = g_iDiscoColors[colorIdx][1];
        int b = g_iDiscoColors[colorIdx][2];

        SetEntityRenderColor(smokeEnt, r, g, b, g_iSmokeAlpha);

        char colorStr[32];
        Format(colorStr, sizeof(colorStr), "%d %d %d", r, g, b);
        SetVariantString(colorStr);
        AcceptEntityInput(smokeEnt, "Color");
    }
}

void DrawSingleTileVertices(int idx, int colorIdx, float life, bool isRingPulse)
{
    if (g_iBeamSprite == -1)
    {
        return;
    }

    int floorAlpha = (g_cvFloorAlpha != null) ? g_cvFloorAlpha.IntValue : 64;
    if (floorAlpha <= 0)
    {
        return;
    }

    float yawRad = DegToRad(g_fStageYaw);
    float cosY = Cosine(yawRad);
    float sinY = Sine(yawRad);

    float outerHalf = (g_fTileSize * 0.5) - 1.0;
    float midHalf   = outerHalf * 0.68;

    int outerColor[4];
    outerColor[0] = g_iDiscoColors[colorIdx][0];
    outerColor[1] = g_iDiscoColors[colorIdx][1];
    outerColor[2] = g_iDiscoColors[colorIdx][2];
    outerColor[3] = floorAlpha;

    int baseMidAlpha = isRingPulse ? 210 : 180;
    int midColor[4];
    midColor[0] = outerColor[0];
    midColor[1] = outerColor[1];
    midColor[2] = outerColor[2];
    midColor[3] = RoundToNearest(float(baseMidAlpha) * (float(floorAlpha) / 255.0));

    float outerWidth = isRingPulse ? 2.2 : 1.8;

    // 2 molduras concentricas (8 TE no total por quadrado)
    DrawSquareBeams(g_vTileCenters[idx], cosY, sinY, outerHalf, 3.4, outerWidth, outerColor, life);
    DrawSquareBeams(g_vTileCenters[idx], cosY, sinY, midHalf,   2.0, 1.3,        midColor,   life);
}

void DrawSquareBeams(const float center[3], float cosY, float sinY, float halfSize, float zOffset, float width, const int color[4], float life)
{
    float v[4][3];
    LocalToWorld2D(center, cosY, sinY, -halfSize, -halfSize, zOffset, v[0]);
    LocalToWorld2D(center, cosY, sinY,  halfSize, -halfSize, zOffset, v[1]);
    LocalToWorld2D(center, cosY, sinY,  halfSize,  halfSize, zOffset, v[2]);
    LocalToWorld2D(center, cosY, sinY, -halfSize,  halfSize, zOffset, v[3]);

    for (int e = 0; e < 4; e++)
    {
        int next = (e + 1) % 4;
        TE_SetupBeamPoints(v[e], v[next], g_iBeamSprite, 0, 0, 0, life, width, width, 0, 0.0, color, 0);
        TE_SendToAll();
    }
}

// ============================================================================
// Helpers de criacao de entidades e matematica
// ============================================================================

int CreateStageProp(const char[] model, const float pos[3], const float ang[3], bool solid)
{
    int ent = CreateEntityByName("prop_dynamic_override");
    if (ent == -1)
    {
        return -1;
    }

    DispatchKeyValue(ent, "model", model);
    DispatchKeyValue(ent, "solid", solid ? "6" : "0");
    DispatchKeyValue(ent, "disableshadows", solid ? "0" : "1");
    DispatchKeyValue(ent, "disablereceiveshadows", "1");

    if (!DispatchSpawn(ent))
    {
        RemoveEntity(ent);
        return -1;
    }

    TeleportEntity(ent, pos, ang, NULL_VECTOR);
    return ent;
}

int CreateTileGlow(const float pos[3], int r, int g, int b, int alpha)
{
    int ent = CreateEntityByName("env_sprite");
    if (ent == -1)
    {
        return -1;
    }

    char colorStr[32], alphaStr[16];
    Format(colorStr, sizeof(colorStr), "%d %d %d", r, g, b);
    IntToString(alpha, alphaStr, sizeof(alphaStr));

    DispatchKeyValue(ent, "model", GLOW_MATERIAL);
    DispatchKeyValue(ent, "rendermode", "5"); // Additive
    DispatchKeyValue(ent, "renderamt", alphaStr);
    DispatchKeyValue(ent, "rendercolor", colorStr);
    DispatchKeyValue(ent, "scale", "0.35");
    DispatchKeyValue(ent, "GlowProxySize", "2.0");
    DispatchKeyValue(ent, "spawnflags", "1"); // Start On

    if (!DispatchSpawn(ent))
    {
        RemoveEntity(ent);
        return -1;
    }

    TeleportEntity(ent, pos, NULL_VECTOR, NULL_VECTOR);
    return ent;
}

int CreateDiscoLight(const float pos[3], int r, int g, int b)
{
    int ent = CreateEntityByName("light_dynamic");
    if (ent == -1)
    {
        return -1;
    }

    char lightStr[32];
    Format(lightStr, sizeof(lightStr), "%d %d %d 255", r, g, b);

    DispatchKeyValue(ent, "_light", lightStr);
    DispatchKeyValue(ent, "brightness", "3");
    DispatchKeyValue(ent, "distance", "260");
    DispatchKeyValue(ent, "spotlight_radius", "160");
    DispatchKeyValue(ent, "inner_cone", "0");
    DispatchKeyValue(ent, "outer_cone", "0");

    if (!DispatchSpawn(ent))
    {
        RemoveEntity(ent);
        return -1;
    }

    TeleportEntity(ent, pos, NULL_VECTOR, NULL_VECTOR);
    AcceptEntityInput(ent, "TurnOn");
    return ent;
}

int CreateLowSmoke(const float pos[3], int r, int g, int b, int alpha)
{
    int ent = CreateEntityByName("env_smokestack");
    if (ent == -1)
    {
        return -1;
    }

    char colorStr[32], alphaStr[16];
    Format(colorStr, sizeof(colorStr), "%d %d %d", r, g, b);
    IntToString(alpha, alphaStr, sizeof(alphaStr));

    DispatchKeyValue(ent, "SmokeMaterial", SMOKE_MATERIAL);
    DispatchKeyValue(ent, "InitialState", "1");
    DispatchKeyValue(ent, "BaseSpread", "34");
    DispatchKeyValue(ent, "SpreadSpeed", "18");
    DispatchKeyValue(ent, "Speed", "8");
    DispatchKeyValue(ent, "StartSize", "18");
    DispatchKeyValue(ent, "EndSize", "42");
    DispatchKeyValue(ent, "Rate", "8");
    DispatchKeyValue(ent, "JetLength", "24");
    DispatchKeyValue(ent, "Twist", "18");
    DispatchKeyValue(ent, "roll", "20");
    DispatchKeyValue(ent, "rendercolor", colorStr);
    DispatchKeyValue(ent, "renderamt", alphaStr);

    if (!DispatchSpawn(ent))
    {
        RemoveEntity(ent);
        return -1;
    }

    TeleportEntity(ent, pos, NULL_VECTOR, NULL_VECTOR);
    AcceptEntityInput(ent, "TurnOn");
    return ent;
}

// ============================================================================
// Spots de luz coloridos do topo (beam_spotlight) com rotacao nativa lenta
// ============================================================================

void CreateTopSpots()
{
    DestroyTopSpots();

    // Altura dos holofotes no topo do tubo (padrao 125.0, ajustavel via l4d2_poledance_spots_z)
    float topZ = (g_cvSpotsZ != null) ? g_cvSpotsZ.FloatValue : 125.0;

    // 4 cores de boate para os spots do topo
    static const int sSpotColors[NUM_SPOTS][3] =
    {
        { 255,   0, 220 }, // Magenta Neon
        {   0, 230, 255 }, // Ciano Eletrico
        {  40, 255,  90 }, // Verde Limao
        { 170,  40, 255 }  // Roxo Ultravioleta
    };

    // 4 direcoes ao redor do topo do tubo
    static const float sCornerSign[NUM_SPOTS][2] =
    {
        {  1.0,  0.0 },
        {  0.0,  1.0 },
        { -1.0,  0.0 },
        {  0.0, -1.0 }
    };

    float yawRad = DegToRad(g_fStageYaw);
    float cosY = Cosine(yawRad);
    float sinY = Sine(yawRad);

    for (int i = 0; i < NUM_SPOTS; i++)
    {
        // Posicao do prop: bem no centro do topo do tubo (offset 0.0)
        LocalToWorld2D(g_vStageOrigin, cosY, sinY, 0.0, 0.0, topZ, g_vSpotOrigins[i]);

        float baseYaw = g_fStageYaw + (float(i) * 90.0);

        // 1) Prop single_light.mdl soldado no centro do topo do tubo
        float propPitch = (g_cvSpotsPitch != null) ? g_cvSpotsPitch.FloatValue : -75.0;
        float propAng[3];
        propAng[0] = propPitch;
        propAng[1] = baseYaw;
        propAng[2] = 0.0;

        int propEnt = CreateStageProp(SPOTLIGHT_MODEL, g_vSpotOrigins[i], propAng, false);
        if (propEnt != -1)
        {
            SetEntProp(propEnt, Prop_Send, "m_nSkin", g_iSpotSkin);
            g_iSpotPropRefs[i] = EntIndexToEntRef(propEnt);
        }

        // 2) Feixe beam_spotlight colorido posicionado na boca da lente (11u para fora e 11u abaixo)
        int beamEnt = CreateEntityByName("beam_spotlight");
        if (beamEnt == -1)
        {
            continue;
        }

        char colorStr[32], flagsStr[16], alphaStr[16];
        Format(colorStr, sizeof(colorStr), "%d %d %d",
            sSpotColors[i][0], sSpotColors[i][1], sSpotColors[i][2]);

        // spawnflags: 1=Start On, 2=No Dynamic Light, 4=Start Rotation On, 8=Reverse Direction (alternado)
        int flags = (i % 2 == 0) ? 7 : 15;
        IntToString(flags, flagsStr, sizeof(flagsStr));

        int spotAlpha = (g_cvSpotsAlpha != null) ? g_cvSpotsAlpha.IntValue : 64;
        IntToString(spotAlpha, alphaStr, sizeof(alphaStr));

        DispatchKeyValue(beamEnt, "spotlightlength", "185");
        DispatchKeyValue(beamEnt, "spotlightwidth", "22");
        DispatchKeyValue(beamEnt, "maxspeed", "36");
        DispatchKeyValue(beamEnt, "HDRColorScale", "0.85");
        DispatchKeyValue(beamEnt, "rendercolor", colorStr);
        DispatchKeyValue(beamEnt, "renderamt", alphaStr);
        DispatchKeyValue(beamEnt, "spawnflags", flagsStr);

        if (!DispatchSpawn(beamEnt))
        {
            RemoveEntity(beamEnt);
            continue;
        }

        float beamPos[3];
        LocalToWorld2D(g_vStageOrigin, cosY, sinY,
            sCornerSign[i][0] * 15.5,
            sCornerSign[i][1] * 15.5,
            topZ - 11.0,
            beamPos);

        float beamAng[3];
        beamAng[0] = 58.0;
        beamAng[1] = baseYaw;
        beamAng[2] = 0.0;

        TeleportEntity(beamEnt, beamPos, beamAng, NULL_VECTOR);
        AcceptEntityInput(beamEnt, "LightOn");
        AcceptEntityInput(beamEnt, "Start");

        g_iSpotRefs[i] = EntIndexToEntRef(beamEnt);
    }
}

void DestroyTopSpots()
{
    for (int i = 0; i < NUM_SPOTS; i++)
    {
        if (g_iSpotRefs[i] != INVALID_ENT_REFERENCE)
        {
            int ent = EntRefToEntIndex(g_iSpotRefs[i]);
            if (ent != INVALID_ENT_REFERENCE && IsValidEntity(ent))
            {
                AcceptEntityInput(ent, "Stop");
                AcceptEntityInput(ent, "LightOff");
                AcceptEntityInput(ent, "Kill");
            }
            g_iSpotRefs[i] = INVALID_ENT_REFERENCE;
        }

        SafeKillRef(g_iSpotPropRefs[i]);
    }
}

void LocalToWorld2D(const float origin[3], float cosY, float sinY, float localX, float localY, float localZ, float out[3])
{
    out[0] = origin[0] + (localX * cosY - localY * sinY);
    out[1] = origin[1] + (localX * sinY + localY * cosY);
    out[2] = origin[2] + localZ;
}

bool GetAimFloorPosition(int client, float outPos[3])
{
    float eyePos[3], eyeAng[3];
    GetClientEyePosition(client, eyePos);
    GetClientEyeAngles(client, eyeAng);

    Handle trace = TR_TraceRayFilterEx(eyePos, eyeAng, MASK_SOLID, RayType_Infinite, TraceFilter_NoClients, client);
    if (TR_DidHit(trace))
    {
        TR_GetEndPosition(outPos, trace);
        delete trace;

        float downStart[3], downEnd[3];
        downStart[0] = outPos[0];
        downStart[1] = outPos[1];
        downStart[2] = outPos[2] + 16.0;
        downEnd[0] = outPos[0];
        downEnd[1] = outPos[1];
        downEnd[2] = outPos[2] - 128.0;

        Handle floorTrace = TR_TraceRayFilterEx(downStart, downEnd, MASK_SOLID, RayType_EndPoint, TraceFilter_NoClients, client);
        if (TR_DidHit(floorTrace))
        {
            TR_GetEndPosition(outPos, floorTrace);
        }
        delete floorTrace;
        return true;
    }

    delete trace;
    return false;
}

public bool TraceFilter_NoClients(int entity, int contentsMask, any client)
{
    return (entity == 0 || entity > MaxClients);
}

void SafeKillRef(int &ref)
{
    if (ref != INVALID_ENT_REFERENCE)
    {
        int ent = EntRefToEntIndex(ref);
        if (ent != INVALID_ENT_REFERENCE && IsValidEntity(ent))
        {
            AcceptEntityInput(ent, "Kill");
        }
        ref = INVALID_ENT_REFERENCE;
    }
}

// ============================================================================
// Musica ambiente 3D em loop (configuravel via cfg/sourcemod/l4d2_witch_poledance.cfg)
// ============================================================================

void PrecacheConfiguredMusic()
{
    if (g_cvMusicPath == null)
    {
        return;
    }

    char soundPath[PLATFORM_MAX_PATH];
    g_cvMusicPath.GetString(soundPath, sizeof(soundPath));
    TrimString(soundPath);

    if (soundPath[0] == '\0')
    {
        return;
    }

    PrecacheSound(soundPath, true);

    if (g_cvMusicDownload != null && g_cvMusicDownload.BoolValue)
    {
        char fullPath[PLATFORM_MAX_PATH];
        Format(fullPath, sizeof(fullPath), "sound/%s", soundPath);
        if (FileExists(fullPath))
        {
            AddFileToDownloadsTable(fullPath);
        }
    }
}

void StartStageMusic()
{
    StopStageMusic();

    if (!g_bStageActive || g_cvMusicEnable == null || !g_cvMusicEnable.BoolValue)
    {
        return;
    }

    char soundPath[PLATFORM_MAX_PATH];
    g_cvMusicPath.GetString(soundPath, sizeof(soundPath));
    TrimString(soundPath);

    if (soundPath[0] == '\0')
    {
        return;
    }

    PrecacheSound(soundPath, true);
    strcopy(g_sActiveMusicPath, sizeof(g_sActiveMusicPath), soundPath);

    PlayStageMusicOnce();

    float loopTime = g_cvMusicDuration.FloatValue;
    if (loopTime > 0.0)
    {
        g_hMusicLoopTimer = CreateTimer(loopTime, Timer_LoopStageMusic, _, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);
    }
}

void StopStageMusic()
{
    if (g_hMusicLoopTimer != null)
    {
        KillTimer(g_hMusicLoopTimer);
        g_hMusicLoopTimer = null;
    }

    if (g_sActiveMusicPath[0] != '\0')
    {
        int poleEnt = EntRefToEntIndex(g_iPolePropRef);
        if (poleEnt != INVALID_ENT_REFERENCE && IsValidEntity(poleEnt))
        {
            StopSound(poleEnt, SNDCHAN_STATIC, g_sActiveMusicPath);
        }
        else
        {
            StopSound(SOUND_FROM_WORLD, SNDCHAN_STATIC, g_sActiveMusicPath);
        }

        g_sActiveMusicPath[0] = '\0';
    }
}

public Action Timer_LoopStageMusic(Handle timer)
{
    if (!g_bStageActive || !g_cvMusicEnable.BoolValue || g_sActiveMusicPath[0] == '\0')
    {
        g_hMusicLoopTimer = null;
        return Plugin_Stop;
    }

    int poleEnt = EntRefToEntIndex(g_iPolePropRef);
    if (poleEnt != INVALID_ENT_REFERENCE && IsValidEntity(poleEnt))
    {
        StopSound(poleEnt, SNDCHAN_STATIC, g_sActiveMusicPath);
    }

    PlayStageMusicOnce();
    return Plugin_Continue;
}

void PlayStageMusicOnce()
{
    if (g_sActiveMusicPath[0] == '\0')
    {
        return;
    }

    int emitEnt = EntRefToEntIndex(g_iPolePropRef);
    if (emitEnt == INVALID_ENT_REFERENCE || !IsValidEntity(emitEnt))
    {
        emitEnt = SOUND_FROM_WORLD;
    }

    float soundPos[3];
    soundPos[0] = g_vStageOrigin[0];
    soundPos[1] = g_vStageOrigin[1];
    soundPos[2] = g_vStageOrigin[2] + 48.0;

    float volume = g_cvMusicVolume.FloatValue;
    int level = g_cvMusicLevel.IntValue;

    EmitSoundToAll(g_sActiveMusicPath, emitEnt, SNDCHAN_STATIC, level, SND_NOFLAGS, volume, SNDPITCH_NORMAL, -1, soundPos);
}

// ============================================================================
// Spawns salvos por mapa (addons/sourcemod/configs/l4d2_cyberzoio_witch_poledance_spawns.cfg)
// + Gatilho por aproximacao de sobreviventes
// ============================================================================

void ResetSavedSpawnState()
{
    g_bHasSavedSpawn = false;
    g_bTriggerArmed = false;
    g_fSavedYaw = 0.0;
    g_bSavedHasTriggerOrigin = false;
    g_bSavedHasTriggerBox = false;
    g_fSavedTriggerDist = 0.0;
    g_fSavedTriggerAutoStop = -1.0;

    for (int i = 0; i < 3; i++)
    {
        g_vSavedOrigin[i] = 0.0;
        g_vSavedTriggerOrigin[i] = 0.0;
        g_vSavedTriggerSize[i] = 0.0;
    }
}

void GetSpawnConfigPath(char[] buffer, int maxlen)
{
    BuildPath(Path_SM, buffer, maxlen, SPAWN_CONFIG_REL);
}

bool LoadCurrentMapSpawn()
{
    ResetSavedSpawnState();

    char cfgPath[PLATFORM_MAX_PATH];
    GetSpawnConfigPath(cfgPath, sizeof(cfgPath));

    if (!FileExists(cfgPath))
    {
        return false;
    }

    KeyValues kv = new KeyValues("PoledanceSpawns");
    if (!kv.ImportFromFile(cfgPath))
    {
        delete kv;
        return false;
    }

    char mapName[64];
    GetCurrentMap(mapName, sizeof(mapName));

    if (!kv.JumpToKey(mapName, false))
    {
        delete kv;
        return false;
    }

    kv.GetVector("origin", g_vSavedOrigin);
    g_fSavedYaw = kv.GetFloat("yaw", 0.0);

    char rawVal[64];

    // Centro opcional do trigger (se omitido, usa a propria origin do palco)
    kv.GetString("trigger_origin", rawVal, sizeof(rawVal), "");
    TrimString(rawVal);
    if (rawVal[0] != '\0')
    {
        kv.GetVector("trigger_origin", g_vSavedTriggerOrigin);
        g_bSavedHasTriggerOrigin = true;
    }

    // Caixa opcional de trigger (X Y Z em units, tem prioridade sobre trigger_distance)
    kv.GetString("trigger_size", rawVal, sizeof(rawVal), "");
    TrimString(rawVal);
    if (rawVal[0] != '\0')
    {
        kv.GetVector("trigger_size", g_vSavedTriggerSize);
        if (g_vSavedTriggerSize[0] > 0.0 && g_vSavedTriggerSize[1] > 0.0 && g_vSavedTriggerSize[2] > 0.0)
        {
            g_bSavedHasTriggerBox = true;
        }
    }

    // Raio opcional do trigger (se <= 0, faz fallback para l4d2_poledance_trigger_distance)
    g_fSavedTriggerDist = kv.GetFloat("trigger_distance", 0.0);
    if (g_fSavedTriggerDist < 0.0)
    {
        g_fSavedTriggerDist = 0.0;
    }

    // Auto-stop opcional por mapa (< 0 usa ConVar global, 0 desliga, > 0 distancia custom)
    kv.GetString("trigger_autostop", rawVal, sizeof(rawVal), "");
    TrimString(rawVal);
    if (rawVal[0] != '\0')
    {
        g_fSavedTriggerAutoStop = kv.GetFloat("trigger_autostop", 0.0);
        if (g_fSavedTriggerAutoStop < 0.0)
        {
            g_fSavedTriggerAutoStop = 0.0;
        }
    }

    delete kv;
    g_bHasSavedSpawn = true;
    return true;
}

bool SaveCurrentMapSpawn(const float origin[3], float yaw, int triggerMode = 0, float customDist = 0.0, const float customSize[3] = {0.0, 0.0, 0.0})
{
    char cfgPath[PLATFORM_MAX_PATH];
    GetSpawnConfigPath(cfgPath, sizeof(cfgPath));

    KeyValues kv = new KeyValues("PoledanceSpawns");
    if (FileExists(cfgPath))
    {
        kv.ImportFromFile(cfgPath);
    }

    char mapName[64];
    GetCurrentMap(mapName, sizeof(mapName));

    kv.JumpToKey(mapName, true);
    kv.SetVector("origin", origin);
    kv.SetFloat("yaw", yaw);

    if (triggerMode == 1)
    {
        kv.DeleteKey("trigger_size");
        if (customDist > 0.0)
        {
            kv.SetFloat("trigger_distance", customDist);
        }
        else
        {
            kv.DeleteKey("trigger_distance");
        }
    }
    else if (triggerMode == 2)
    {
        kv.DeleteKey("trigger_distance");
        kv.SetVector("trigger_size", customSize);
    }

    kv.Rewind();

    bool ok = kv.ExportToFile(cfgPath);
    delete kv;
    return ok;
}

bool DeleteCurrentMapSpawn()
{
    char cfgPath[PLATFORM_MAX_PATH];
    GetSpawnConfigPath(cfgPath, sizeof(cfgPath));

    if (!FileExists(cfgPath))
    {
        return false;
    }

    KeyValues kv = new KeyValues("PoledanceSpawns");
    if (!kv.ImportFromFile(cfgPath))
    {
        delete kv;
        return false;
    }

    char mapName[64];
    GetCurrentMap(mapName, sizeof(mapName));

    if (!kv.JumpToKey(mapName, false))
    {
        delete kv;
        return false;
    }

    kv.DeleteThis();
    kv.Rewind();
    bool ok = kv.ExportToFile(cfgPath);
    delete kv;
    return ok;
}

void LoadAndArmMapSpawn()
{
    StopTriggerTimer();

    if (!LoadCurrentMapSpawn())
    {
        return;
    }

    // Se gatilho por aproximacao estiver desligado (0), spawna imediatamente no inicio do round
    if (g_cvTriggerEnable != null && !g_cvTriggerEnable.BoolValue)
    {
        if (!g_bStageActive)
        {
            g_vStageOrigin[0] = g_vSavedOrigin[0];
            g_vStageOrigin[1] = g_vSavedOrigin[1];
            g_vStageOrigin[2] = g_vSavedOrigin[2];
            g_fStageYaw = g_fSavedYaw;
            BuildStage();
        }
        return;
    }

    // Arma o gatilho por aproximacao
    g_bTriggerArmed = true;
    g_hTriggerTimer = CreateTimer(0.5, Timer_CheckProximityTrigger, _, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);
}

void StopTriggerTimer()
{
    if (g_hTriggerTimer != null)
    {
        KillTimer(g_hTriggerTimer);
        g_hTriggerTimer = null;
    }
}

public Action Timer_CheckProximityTrigger(Handle timer)
{
    if (!g_bHasSavedSpawn)
    {
        g_hTriggerTimer = null;
        return Plugin_Stop;
    }

    float triggerCenter[3];
    if (g_bSavedHasTriggerOrigin)
    {
        triggerCenter[0] = g_vSavedTriggerOrigin[0];
        triggerCenter[1] = g_vSavedTriggerOrigin[1];
        triggerCenter[2] = g_vSavedTriggerOrigin[2];
    }
    else
    {
        triggerCenter[0] = g_vSavedOrigin[0];
        triggerCenter[1] = g_vSavedOrigin[1];
        triggerCenter[2] = g_vSavedOrigin[2];
    }

    float triggerDist = (g_fSavedTriggerDist > 0.0)
        ? g_fSavedTriggerDist
        : ((g_cvTriggerDist != null) ? g_cvTriggerDist.FloatValue : 350.0);

    float autoStopDist = (g_fSavedTriggerAutoStop >= 0.0)
        ? g_fSavedTriggerAutoStop
        : ((g_cvTriggerAutoStop != null) ? g_cvTriggerAutoStop.FloatValue : 0.0);

    float halfX = g_vSavedTriggerSize[0] * 0.5;
    float halfY = g_vSavedTriggerSize[1] * 0.5;
    float halfZ = g_vSavedTriggerSize[2] * 0.5;

    float minDist = 999999.0;
    bool foundSurvivor = false;
    bool survivorInTrigger = false;

    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || GetClientTeam(i) != 2 || !IsPlayerAlive(i))
        {
            continue;
        }

        float pos[3];
        GetClientAbsOrigin(i, pos);
        float d = GetVectorDistance(pos, triggerCenter);
        if (d < minDist)
        {
            minDist = d;
            foundSurvivor = true;
        }

        if (!survivorInTrigger)
        {
            if (g_bSavedHasTriggerBox)
            {
                if (FloatAbs(pos[0] - triggerCenter[0]) <= halfX
                    && FloatAbs(pos[1] - triggerCenter[1]) <= halfY
                    && FloatAbs(pos[2] - triggerCenter[2]) <= halfZ)
                {
                    survivorInTrigger = true;
                }
            }
            else if (d <= triggerDist)
            {
                survivorInTrigger = true;
            }
        }
    }

    if (!foundSurvivor)
    {
        return Plugin_Continue;
    }

    // Ativa o evento quando o primeiro sobrevivente entra na area/raio do gatilho
    if (!g_bStageActive && g_bTriggerArmed && survivorInTrigger)
    {
        g_bTriggerArmed = false;
        g_vStageOrigin[0] = g_vSavedOrigin[0];
        g_vStageOrigin[1] = g_vSavedOrigin[1];
        g_vStageOrigin[2] = g_vSavedOrigin[2];
        g_fStageYaw = g_fSavedYaw;
        BuildStage();

        // Se nao houver auto-stop configurado, nao precisa mais checar proximidade neste round
        if (autoStopDist <= 0.0)
        {
            g_hTriggerTimer = null;
            return Plugin_Stop;
        }
    }
    // Se auto-stop estiver ativo e todos se afastaram, desliga e re-arma
    else if (g_bStageActive && autoStopDist > 0.0 && !survivorInTrigger && minDist >= autoStopDist)
    {
        DestroyStage();
        g_bTriggerArmed = true;
    }

    return Plugin_Continue;
}
