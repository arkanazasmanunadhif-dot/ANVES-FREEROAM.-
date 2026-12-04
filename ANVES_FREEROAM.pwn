/*
    ANVES FREEROAM - Gamemode Freeroam Indonesia
    Platform : open.mp (omp-stdlib) / kompatibel SA-MP 0.3.7
    Compiler : Pawn 3.10.x dengan opsi  -;+ -(+
    Semua teks untuk pemain memakai Bahasa Indonesia.
*/

#include <a_samp>

// ---------------------------------------------------------------------------
// Cadangan deklarasi native.
// Dipakai hanya jika include a_samp milikmu tidak lengkap (tidak punya fungsi
// ini). Jika include sudah lengkap, blok ini otomatis dilewati.
// ---------------------------------------------------------------------------
#if !defined INVALID_OBJECT_ID
    #define INVALID_OBJECT_ID 0xFFFF
#endif
#if !defined LinkVehicleToInterior
    native LinkVehicleToInterior(vehicleid, interiorid);
#endif
#if !defined SetVehicleVirtualWorld
    native SetVehicleVirtualWorld(vehicleid, worldid);
#endif
#if !defined GetVehicleZAngle
    native GetVehicleZAngle(vehicleid, &Float:z_angle);
#endif
#if !defined CreateObject
    native CreateObject(modelid, Float:X, Float:Y, Float:Z, Float:rX, Float:rY, Float:rZ, Float:DrawDistance = 0.0);
#endif
#if !defined DestroyObject
    native DestroyObject(objectid);
#endif
#if !defined AttachObjectToVehicle
    native AttachObjectToVehicle(objectid, vehicleid, Float:OffsetX, Float:OffsetY, Float:OffsetZ, Float:RotX, Float:RotY, Float:RotZ);
#endif
#if !defined GetVehicleComponentInSlot
    native GetVehicleComponentInSlot(vehicleid, slot);
#endif
#if !defined GetVehicleComponentType
    native GetVehicleComponentType(component);
#endif
#if !defined AddVehicleComponent
    native AddVehicleComponent(vehicleid, componentid);
#endif
#if !defined RemoveVehicleComponent
    native RemoveVehicleComponent(vehicleid, componentid);
#endif
#if !defined PLAYER_MARKERS_MODE_GLOBAL
    #define PLAYER_MARKERS_MODE_GLOBAL 1
#endif
#if !defined fopen
    enum filemode
    {
        io_read,
        io_write,
        io_readwrite,
        io_append
    }
    native File:fopen(const name[], filemode:mode = io_readwrite);
    native bool:fclose(File:handle);
    native fwrite(File:handle, const string[]);
    native fread(File:handle, string[], size = sizeof string, bool:pack = false);
    native bool:fexist(const pattern[]);
#endif

// ---------------------------------------------------------------------------
// Pengaturan umum
// ---------------------------------------------------------------------------
#define GM_NAME          "ANVES FREEROAM | Indonesia"

#define SPAWN_X          1685.0
#define SPAWN_Y          -2333.0
#define SPAWN_Z          13.5
#define SPAWN_A          0.0

#define PTD_NONE         (PlayerText:0xFFFF)
#define SAVE_LEN         18

// ID dialog
#define DIALOG_HELP          1001
#define DIALOG_WEAPONS       1002
#define DIALOG_LOKASI        1003
#define DIALOG_GOTO          1004
#define DIALOG_CAR_PREVIEW   1100
#define DIALOG_CAR_INPUT     1101
#define DIALOG_SKIN_PREVIEW  1110
#define DIALOG_SKIN_INPUT    1111
#define DIALOG_TUNE          1200
#define DIALOG_MOD           1201
#define DIALOG_PERF          1202
#define DIALOG_COLOR         1203
#define DIALOG_COLOR_INPUT   1204
#define DIALOG_NEON          1205

// Warna pesan
#define COLOR_WHITE      0xFFFFFFFF
#define COLOR_CYAN       0x33CCFFFF
#define COLOR_RED        0xFF6666FF
#define COLOR_GREEN      0x66FF66FF

// ---------------------------------------------------------------------------
// Data
// ---------------------------------------------------------------------------
new g_CarModel[MAX_PLAYERS];
new g_SkinPreview[MAX_PLAYERS];
new g_Skin[MAX_PLAYERS];
new PlayerText:g_PreviewTD[MAX_PLAYERS];
new g_PlayerVeh[MAX_PLAYERS];
new g_ModSlot[MAX_PLAYERS];
new g_ModCur[MAX_PLAYERS][14];
new g_SavedCar[MAX_PLAYERS][SAVE_LEN];
new bool:g_HasSaved[MAX_PLAYERS];

new g_VehColor1[MAX_VEHICLES];
new g_VehColor2[MAX_VEHICLES];
new g_NeonObj[MAX_VEHICLES][2];
new g_NeonColor[MAX_VEHICLES];

// Kendaraan populer (harus urut naik)
new const g_Popular[] =
{
    402, 411, 415, 425, 432, 444, 446, 463, 468, 480, 481, 487, 495, 506,
    513, 520, 521, 522, 534, 535, 541, 556, 559, 560, 562, 565, 567, 579
};

// ID senjata sesuai urutan menu /weapons
new const g_WeaponIDs[27] =
{
    1, 2, 3, 4, 5, 6, 7, 8, 9, 16, 17, 18, 22, 23, 24, 25, 26, 27, 28, 29,
    30, 31, 33, 34, 35, 37, 38
};

// Model yang tidak bisa dimodifikasi (motor, kapal, pesawat, heli, kereta, trailer, RC)
new const g_NoTune[] =
{
    448, 461, 462, 463, 468, 471, 481, 509, 510, 521, 522, 523, 581, 586,
    430, 446, 452, 453, 454, 472, 473, 484, 493, 595,
    417, 425, 447, 469, 487, 488, 497, 548, 563,
    460, 476, 511, 512, 513, 519, 520, 539, 553, 577, 592, 593,
    449, 537, 538, 569, 590,
    435, 450, 591, 606, 607, 608,
    441, 464, 465, 501, 564, 594
};

// Slot komponen kendaraan (0-13)
new const g_SlotNames[14][] =
{
    "Spoiler", "Kap Mesin", "Atap", "Side Skirt", "Lampu Depan", "Nitro", "Knalpot",
    "Velg", "Stereo", "Hydraulics", "Bumper Depan", "Bumper Belakang",
    "Ventilasi Kanan", "Ventilasi Kiri"
};

// Item menu tune 1..9 -> slot komponen
new const g_TuneSlot[10] = { -1, 7, 0, 10, 11, 2, 3, 6, 1, 4 };

// Neon
new const g_NeonModels[6] = { 18647, 18648, 18649, 18650, 18651, 18652 };
new const g_NeonNames[6][] = { "Merah", "Biru", "Hijau", "Kuning", "Pink", "Putih" };

// Warna preset
new const g_ColorIDs[6] = { 0, 1, 3, 79, 86, 6 };

// ---------------------------------------------------------------------------
// Fungsi bantu umum
// ---------------------------------------------------------------------------

// Memecah "/perintah parameter" menjadi cmd dan params
stock SplitCommand(const text[], cmd[], cmdsize, params[], paramsize)
{
    new i = 0, j = 0;
    while (text[i] == ' ') i++;
    while (text[i] > ' ' && j < cmdsize - 1)
    {
        cmd[j] = text[i];
        j++;
        i++;
    }
    cmd[j] = EOS;
    while (text[i] == ' ') i++;
    j = 0;
    while (text[i] != EOS && j < paramsize - 1)
    {
        params[j] = text[i];
        j++;
        i++;
    }
    while (j > 0 && params[j - 1] == ' ') j--;
    params[j] = EOS;
    return 1;
}

// Cari pemain dari ID atau potongan nama
stock FindPlayerTarget(const str[])
{
    if (str[0] == EOS) return INVALID_PLAYER_ID;

    new bool:numeric = true;
    for (new i = 0; str[i] != EOS; i++)
    {
        if (str[i] < '0' || str[i] > '9')
        {
            numeric = false;
            break;
        }
    }

    if (numeric)
    {
        new id = strval(str);
        if (id >= 0 && id < MAX_PLAYERS && IsPlayerConnected(id)) return id;
        return INVALID_PLAYER_ID;
    }

    new name[MAX_PLAYER_NAME + 1];
    for (new p = 0; p < MAX_PLAYERS; p++)
    {
        if (!IsPlayerConnected(p)) continue;
        GetPlayerName(p, name, sizeof(name));
        if (strfind(name, str, true) != -1) return p;
    }
    return INVALID_PLAYER_ID;
}

stock StepModel(current, step)
{
    new m = current + step;
    if (m > 611) m = 400;
    if (m < 400) m = 611;
    return m;
}

stock StepSkin(current, step)
{
    new s = current;
    do
    {
        s += step;
        if (s > 311) s = 0;
        if (s < 0) s = 311;
    }
    while (s == 74); // skin 74 tidak valid
    return s;
}

stock IsValidSkin(skinid)
{
    if (skinid < 0 || skinid > 311 || skinid == 74) return 0;
    return 1;
}

stock IsTunableModel(modelid)
{
    for (new i = 0; i < sizeof(g_NoTune); i++)
    {
        if (g_NoTune[i] == modelid) return 0;
    }
    return 1;
}

stock TeleportPlayer(playerid, Float:x, Float:y, Float:z, Float:a, interior, vw)
{
    new vehicleid = GetPlayerVehicleID(playerid);
    SetPlayerInterior(playerid, interior);
    SetPlayerVirtualWorld(playerid, vw);
    if (vehicleid != 0 && GetPlayerState(playerid) == PLAYER_STATE_DRIVER)
    {
        SetVehiclePos(vehicleid, x, y, z);
        SetVehicleZAngle(vehicleid, a);
        LinkVehicleToInterior(vehicleid, interior);
        SetVehicleVirtualWorld(vehicleid, vw);
    }
    else
    {
        SetPlayerPos(playerid, x, y, z);
        SetPlayerFacingAngle(playerid, a);
    }
    SetCameraBehindPlayer(playerid);
    return 1;
}

// ---------------------------------------------------------------------------
// Preview (textdraw model) untuk kendaraan dan skin
// ---------------------------------------------------------------------------
stock HidePreview(playerid)
{
    if (g_PreviewTD[playerid] != PTD_NONE)
    {
        PlayerTextDrawHide(playerid, g_PreviewTD[playerid]);
        PlayerTextDrawDestroy(playerid, g_PreviewTD[playerid]);
        g_PreviewTD[playerid] = PTD_NONE;
    }
    return 1;
}

stock ShowPreview(playerid, modelid, isVehicle)
{
    HidePreview(playerid);
    new PlayerText:td = CreatePlayerTextDraw(playerid, 25.0, 135.0, "_");
    g_PreviewTD[playerid] = td;
    PlayerTextDrawFont(playerid, td, 5);
    PlayerTextDrawLetterSize(playerid, td, 0.5, 1.0);
    PlayerTextDrawTextSize(playerid, td, 130.0, 150.0);
    PlayerTextDrawSetOutline(playerid, td, 0);
    PlayerTextDrawSetShadow(playerid, td, 0);
    PlayerTextDrawColor(playerid, td, COLOR_WHITE);
    PlayerTextDrawBackgroundColor(playerid, td, 0x00000088);
    PlayerTextDrawSetPreviewModel(playerid, td, modelid);
    if (isVehicle) PlayerTextDrawSetPreviewRot(playerid, td, -16.0, 0.0, -55.0, 1.0);
    else PlayerTextDrawSetPreviewRot(playerid, td, 0.0, 0.0, 0.0, 1.0);
    PlayerTextDrawShow(playerid, td);
    return 1;
}

stock ShowCarPreviewDialog(playerid)
{
    new title[64];
    format(title, sizeof(title), "Preview Kendaraan - Model %d", g_CarModel[playerid]);
    ShowPlayerDialog(playerid, DIALOG_CAR_PREVIEW, DIALOG_STYLE_LIST, title,
        "Model berikutnya\nModel sebelumnya\nMaju 10 model\nMundur 10 model\nKendaraan populer berikutnya\nMasukkan ID model\nSpawn kendaraan ini",
        "Pilih", "Tutup");
    ShowPreview(playerid, g_CarModel[playerid], 1);
    return 1;
}

stock ShowSkinPreviewDialog(playerid)
{
    new title[64];
    format(title, sizeof(title), "Preview Skin - ID %d", g_SkinPreview[playerid]);
    ShowPlayerDialog(playerid, DIALOG_SKIN_PREVIEW, DIALOG_STYLE_LIST, title,
        "Skin berikutnya\nSkin sebelumnya\nMaju 10 skin\nMundur 10 skin\nMasukkan ID skin\nPakai skin ini",
        "Pilih", "Tutup");
    ShowPreview(playerid, g_SkinPreview[playerid], 0);
    return 1;
}

// ---------------------------------------------------------------------------
// Neon
// ---------------------------------------------------------------------------
stock RemoveVehicleNeon(vehicleid)
{
    if (vehicleid < 1 || vehicleid >= MAX_VEHICLES) return 0;
    for (new i = 0; i < 2; i++)
    {
        if (g_NeonObj[vehicleid][i] != INVALID_OBJECT_ID)
        {
            DestroyObject(g_NeonObj[vehicleid][i]);
            g_NeonObj[vehicleid][i] = INVALID_OBJECT_ID;
        }
    }
    g_NeonColor[vehicleid] = -1;
    return 1;
}

stock ApplyVehicleNeon(vehicleid, idx)
{
    if (idx < 0 || idx > 5) return 0;
    RemoveVehicleNeon(vehicleid);
    g_NeonObj[vehicleid][0] = CreateObject(g_NeonModels[idx], 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 300.0);
    g_NeonObj[vehicleid][1] = CreateObject(g_NeonModels[idx], 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 300.0);
    AttachObjectToVehicle(g_NeonObj[vehicleid][0], vehicleid, -0.8, 0.0, -0.7, 0.0, 0.0, 0.0);
    AttachObjectToVehicle(g_NeonObj[vehicleid][1], vehicleid, 0.8, 0.0, -0.7, 0.0, 0.0, 0.0);
    g_NeonColor[vehicleid] = idx;
    return 1;
}

// ---------------------------------------------------------------------------
// Kendaraan pemain
// ---------------------------------------------------------------------------
stock SetVehColors(vehicleid, c1, c2)
{
    g_VehColor1[vehicleid] = c1;
    g_VehColor2[vehicleid] = c2;
    ChangeVehicleColor(vehicleid, c1, c2);
    return 1;
}

stock IsVehicleOccupiedByOther(vehicleid, ignoreid)
{
    for (new i = 0; i < MAX_PLAYERS; i++)
    {
        if (i == ignoreid || !IsPlayerConnected(i)) continue;
        if (GetPlayerVehicleID(i) == vehicleid) return 1;
    }
    return 0;
}

stock RemoveOwnedVehicle(playerid)
{
    new v = g_PlayerVeh[playerid];
    if (v != INVALID_VEHICLE_ID)
    {
        if (!IsVehicleOccupiedByOther(v, playerid))
        {
            RemoveVehicleNeon(v);
            DestroyVehicle(v);
        }
        g_PlayerVeh[playerid] = INVALID_VEHICLE_ID;
    }
    return 1;
}

// Mengembalikan kendaraan yang dikendarai pemain jika boleh dimodifikasi
stock GetTuneVehicle(playerid)
{
    new vehicleid = GetPlayerVehicleID(playerid);
    if (vehicleid == 0)
    {
        SendClientMessage(playerid, COLOR_RED, "Kamu harus berada di dalam kendaraan. Modifikasi bisa dilakukan di mana saja.");
        return 0;
    }
    if (GetPlayerState(playerid) != PLAYER_STATE_DRIVER)
    {
        SendClientMessage(playerid, COLOR_RED, "Hanya pengemudi yang bisa memodifikasi kendaraan.");
        return 0;
    }
    if (!IsTunableModel(GetVehicleModel(vehicleid)))
    {
        SendClientMessage(playerid, COLOR_RED, "Kendaraan jenis ini tidak bisa dimodifikasi.");
        return 0;
    }
    return vehicleid;
}

// ---------------------------------------------------------------------------
// Simpan / muat modifikasi kendaraan
// ---------------------------------------------------------------------------
stock GetSaveFileName(playerid, path[], size)
{
    new name[MAX_PLAYER_NAME + 1], clean[MAX_PLAYER_NAME + 1];
    GetPlayerName(playerid, name, sizeof(name));
    for (new i = 0; name[i] != EOS; i++)
    {
        new c = name[i];
        if ((c >= '0' && c <= '9') || (c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z')) clean[i] = c;
        else clean[i] = '_';
    }
    format(path, size, "anves_car_%s.txt", clean);
    return 1;
}

stock SaveCarFile(playerid)
{
    new path[64], line[16];
    GetSaveFileName(playerid, path, sizeof(path));
    new File:f = fopen(path, io_write);
    if (!f) return 0;
    for (new i = 0; i < SAVE_LEN; i++)
    {
        format(line, sizeof(line), "%d\n", g_SavedCar[playerid][i]);
        fwrite(f, line);
    }
    fclose(f);
    return 1;
}

stock LoadSavedCarFile(playerid)
{
    g_HasSaved[playerid] = false;
    new path[64], line[32];
    GetSaveFileName(playerid, path, sizeof(path));
    if (!fexist(path)) return 0;
    new File:f = fopen(path, io_read);
    if (!f) return 0;
    new n = 0;
    while (n < SAVE_LEN && fread(f, line))
    {
        g_SavedCar[playerid][n] = strval(line);
        n++;
    }
    fclose(f);
    if (n == SAVE_LEN && g_SavedCar[playerid][0] >= 400 && g_SavedCar[playerid][0] <= 611)
    {
        g_HasSaved[playerid] = true;
        return 1;
    }
    return 0;
}

stock CaptureCar(playerid, vehicleid)
{
    g_SavedCar[playerid][0] = GetVehicleModel(vehicleid);
    g_SavedCar[playerid][1] = g_VehColor1[vehicleid];
    g_SavedCar[playerid][2] = g_VehColor2[vehicleid];
    g_SavedCar[playerid][3] = g_NeonColor[vehicleid];
    for (new slot = 0; slot < 14; slot++)
    {
        g_SavedCar[playerid][4 + slot] = GetVehicleComponentInSlot(vehicleid, slot);
    }
    g_HasSaved[playerid] = true;
    return 1;
}

stock ApplySavedCar(playerid, vehicleid)
{
    SetVehColors(vehicleid, g_SavedCar[playerid][1], g_SavedCar[playerid][2]);
    for (new slot = 0; slot < 14; slot++)
    {
        new comp = g_SavedCar[playerid][4 + slot];
        if (comp >= 1000 && comp <= 1193) AddVehicleComponent(vehicleid, comp);
    }
    if (g_SavedCar[playerid][3] >= 0 && g_SavedCar[playerid][3] <= 5)
    {
        ApplyVehicleNeon(vehicleid, g_SavedCar[playerid][3]);
    }
    return 1;
}

// ---------------------------------------------------------------------------
// Spawn kendaraan
// ---------------------------------------------------------------------------
stock SpawnPlayerVehicle(playerid, modelid)
{
    if (modelid < 400 || modelid > 611) return 0;

    new Float:x, Float:y, Float:z, Float:a;
    new oldveh = GetPlayerVehicleID(playerid);
    if (oldveh != 0)
    {
        GetVehiclePos(oldveh, x, y, z);
        GetVehicleZAngle(oldveh, a);
    }
    else
    {
        GetPlayerPos(playerid, x, y, z);
        GetPlayerFacingAngle(playerid, a);
    }

    RemoveOwnedVehicle(playerid);

    new c1 = random(127), c2 = random(127);
    new vehicleid = CreateVehicle(modelid,
        x + (3.0 * floatsin(-a, degrees)), y + (3.0 * floatcos(-a, degrees)), z + 1.0,
        a, c1, c2, -1);

    if (vehicleid == INVALID_VEHICLE_ID)
    {
        SendClientMessage(playerid, COLOR_RED, "Kendaraan gagal dibuat. Slot kendaraan server mungkin penuh.");
        return 0;
    }

    g_PlayerVeh[playerid] = vehicleid;
    g_VehColor1[vehicleid] = c1;
    g_VehColor2[vehicleid] = c2;
    g_NeonColor[vehicleid] = -1;
    for (new s = 0; s < 14; s++) g_ModCur[playerid][s] = 0;

    LinkVehicleToInterior(vehicleid, GetPlayerInterior(playerid));
    SetVehicleVirtualWorld(vehicleid, GetPlayerVirtualWorld(playerid));
    PutPlayerInVehicle(playerid, vehicleid, 0);
    SendClientMessage(playerid, COLOR_CYAN, "Kendaraan berhasil di-spawn. Selamat berkendara!");

    if (g_HasSaved[playerid] && g_SavedCar[playerid][0] == modelid && IsTunableModel(modelid))
    {
        ApplySavedCar(playerid, vehicleid);
        SendClientMessage(playerid, COLOR_GREEN, "Modifikasi tersimpan untuk model ini otomatis dipasang.");
    }
    return 1;
}

// ---------------------------------------------------------------------------
// Tuning
// ---------------------------------------------------------------------------
stock ShowTuneDialog(playerid)
{
    ShowPlayerDialog(playerid, DIALOG_TUNE, DIALOG_STYLE_LIST, "ANVES FREEROAM - Tuning Kendaraan",
        "Warna kendaraan\nVelg\nSpoiler\nBumper depan\nBumper belakang\nAtap\nSide skirt\nKnalpot\nKap mesin\nLampu depan\nNeon\nPerforma (nitro, hydraulics)\nSimpan modifikasi (/savecar)\nLepas semua modifikasi",
        "Pilih", "Tutup");
    return 1;
}

stock ShowModDialog(playerid, vehicleid)
{
    new title[96], slot = g_ModSlot[playerid];
    new comp = GetVehicleComponentInSlot(vehicleid, slot);
    if (comp >= 1000) format(title, sizeof(title), "Tuning %s - terpasang: %d", g_SlotNames[slot], comp);
    else format(title, sizeof(title), "Tuning %s - belum terpasang", g_SlotNames[slot]);
    ShowPlayerDialog(playerid, DIALOG_MOD, DIALOG_STYLE_LIST, title,
        "Pilihan berikutnya\nPilihan sebelumnya\nLepas komponen ini\nKembali ke menu tuning",
        "Pilih", "Selesai");
    return 1;
}

stock ShowPerfDialog(playerid)
{
    ShowPlayerDialog(playerid, DIALOG_PERF, DIALOG_STYLE_LIST, "Upgrade Performa",
        "Nitro 2x\nNitro 5x\nNitro 10x\nHydraulics\nStereo\nMesin super (darah kendaraan penuh)\nKembali ke menu tuning",
        "Pasang", "Tutup");
    return 1;
}

stock ShowColorDialog(playerid)
{
    ShowPlayerDialog(playerid, DIALOG_COLOR, DIALOG_STYLE_LIST, "Warna Kendaraan",
        "Hitam\nPutih\nMerah\nBiru\nHijau\nKuning\nWarna sendiri (ID 0-255)",
        "Pasang", "Tutup");
    return 1;
}

stock ShowNeonDialog(playerid)
{
    ShowPlayerDialog(playerid, DIALOG_NEON, DIALOG_STYLE_LIST, "Neon Kendaraan",
        "Neon merah\nNeon biru\nNeon hijau\nNeon kuning\nNeon pink\nNeon putih\nLepas neon",
        "Pasang", "Tutup");
    return 1;
}

// Pindah ke komponen berikutnya/sebelumnya pada slot tertentu
stock CycleVehicleComponent(vehicleid, slot, dir, &current)
{
    new comp = current;
    if (comp < 1000 || comp > 1193) comp = (dir > 0) ? 999 : 1194;

    for (new i = 0; i < 200; i++)
    {
        comp += dir;
        if (comp > 1193) comp = 1000;
        else if (comp < 1000) comp = 1193;

        if (GetVehicleComponentType(comp) != slot) continue;
        if (AddVehicleComponent(vehicleid, comp))
        {
            if (GetVehicleComponentInSlot(vehicleid, slot) == comp)
            {
                current = comp;
                return comp;
            }
        }
    }
    return 0;
}

stock RemoveAllMods(vehicleid)
{
    for (new slot = 0; slot < 14; slot++)
    {
        new comp = GetVehicleComponentInSlot(vehicleid, slot);
        if (comp >= 1000) RemoveVehicleComponent(vehicleid, comp);
    }
    RemoveVehicleNeon(vehicleid);
    return 1;
}

// ---------------------------------------------------------------------------
// Callback utama
// ---------------------------------------------------------------------------
main()
{
}

public OnGameModeInit()
{
    SetGameModeText(GM_NAME);
    // Pastikan hostname benar walau panel hosting memakai config lain
    SendRconCommand("hostname ANVES FREEROAM | Bebas Bermain, Bebas Berekspresi");

    ShowPlayerMarkers(PLAYER_MARKERS_MODE_GLOBAL);
    ShowNameTags(1);
    SetWorldTime(12);
    SetWeather(10);
    UsePlayerPedAnims();
    AddPlayerClass(0, SPAWN_X, SPAWN_Y, SPAWN_Z, SPAWN_A, 0, 0, 0, 0, 0, 0);

    for (new v = 0; v < MAX_VEHICLES; v++)
    {
        g_NeonObj[v][0] = INVALID_OBJECT_ID;
        g_NeonObj[v][1] = INVALID_OBJECT_ID;
        g_NeonColor[v] = -1;
    }

    print("[ANVES FREEROAM] Gamemode berhasil dimuat.");
    return 1;
}

public OnGameModeExit()
{
    return 1;
}

public OnPlayerConnect(playerid)
{
    g_PreviewTD[playerid] = PTD_NONE;
    g_PlayerVeh[playerid] = INVALID_VEHICLE_ID;
    g_CarModel[playerid] = 411;
    g_SkinPreview[playerid] = 0;
    g_Skin[playerid] = 0;
    g_ModSlot[playerid] = 0;
    for (new s = 0; s < 14; s++) g_ModCur[playerid][s] = 0;
    LoadSavedCarFile(playerid);

    SendClientMessage(playerid, COLOR_CYAN, "Selamat datang di ANVES FREEROAM!");
    SendClientMessage(playerid, COLOR_WHITE, "Ketik /help untuk melihat daftar command. Selamat bermain!");
    return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
    HidePreview(playerid);
    RemoveOwnedVehicle(playerid);
    return 1;
}

public OnPlayerRequestClass(playerid, classid)
{
    // Lewati layar pilih kelas: langsung spawn di titik spawn
    SetSpawnInfo(playerid, NO_TEAM, g_Skin[playerid], SPAWN_X, SPAWN_Y, SPAWN_Z, SPAWN_A, 0, 0, 0, 0, 0, 0);
    SpawnPlayer(playerid);
    return 1;
}

public OnPlayerSpawn(playerid)
{
    SetPlayerSkin(playerid, g_Skin[playerid]);
    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerHealth(playerid, 100.0);
    SetPlayerArmour(playerid, 0.0);
    SetCameraBehindPlayer(playerid);
    return 1;
}

public OnVehicleDeath(vehicleid, killerid)
{
    RemoveVehicleNeon(vehicleid);
    return 1;
}

// ---------------------------------------------------------------------------
// Command
// ---------------------------------------------------------------------------
public OnPlayerCommandText(playerid, cmdtext[])
{
    new cmd[32], params[128];
    SplitCommand(cmdtext, cmd, sizeof(cmd), params, sizeof(params));

    // /help
    if (!strcmp(cmd, "/help", true) || !strcmp(cmd, "/bantuan", true) || !strcmp(cmd, "/cmds", true))
    {
        new str[1024];
        str[0] = EOS;
        strcat(str, "{FFFFFF}/car {AAAAAA}- Preview dan spawn kendaraan  (/car [model 400-611])\n");
        strcat(str, "{FFFFFF}/skin {AAAAAA}- Preview dan ganti skin  (/skin [ID 0-311])\n");
        strcat(str, "{FFFFFF}/weapons {AAAAAA}- Menu pilihan senjata  (/takeweapon hapus senjata)\n");
        strcat(str, "{FFFFFF}/goto {AAAAAA}- Teleport ke pemain  (/goto [ID/nama])\n");
        strcat(str, "{FFFFFF}/lokasi {AAAAAA}- Teleport ke tempat terkenal\n");
        strcat(str, "{FFFFFF}/heal {AAAAAA}- Pulihkan darah dan armor\n");
        strcat(str, "{FFFFFF}/fix {AAAAAA}- Perbaiki kendaraan\n");
        strcat(str, "{FFFFFF}/tune {AAAAAA}- Menu modifikasi kendaraan (di mana saja)\n");
        strcat(str, "{FFFFFF}/color {AAAAAA}- Warna kendaraan  (/color [ID1] [ID2])\n");
        strcat(str, "{FFFFFF}/neon {AAAAAA}- Pasang neon kendaraan\n");
        strcat(str, "{FFFFFF}/savecar {AAAAAA}- Simpan modifikasi kendaraan  (/loadcar untuk memasang)\n");
        strcat(str, "{FFFFFF}/spawn {AAAAAA}- Kembali ke titik spawn\n");
        ShowPlayerDialog(playerid, DIALOG_HELP, DIALOG_STYLE_MSGBOX, "ANVES FREEROAM - Bantuan", str, "Tutup", "");
        return 1;
    }

    // /weapons
    if (!strcmp(cmd, "/weapons", true) || !strcmp(cmd, "/weapon", true) || !strcmp(cmd, "/senjata", true))
    {
        ShowPlayerDialog(playerid, DIALOG_WEAPONS, DIALOG_STYLE_LIST, "ANVES FREEROAM - Pilih Senjata",
            "Brass Knuckles\nGolf Club\nNightstick\nKnife\nBaseball Bat\nShovel\nPool Cue\nKatana\nChainsaw\nGrenade\nTear Gas\nMolotov\n9mm\nSilenced 9mm\nDesert Eagle\nShotgun\nSawnoff Shotgun\nCombat Shotgun\nMicro SMG\nMP5\nAK-47\nM4\nRifle\nSniper Rifle\nRPG\nFlamethrower\nMinigun",
            "Ambil", "Batal");
        return 1;
    }

    if (!strcmp(cmd, "/takeweapon", true))
    {
        ResetPlayerWeapons(playerid);
        SendClientMessage(playerid, COLOR_CYAN, "Semua senjata sudah dihapus.");
        return 1;
    }

    // /heal
    if (!strcmp(cmd, "/heal", true))
    {
        SetPlayerHealth(playerid, 100.0);
        SetPlayerArmour(playerid, 100.0);
        SendClientMessage(playerid, COLOR_CYAN, "Darah dan armor berhasil dipulihkan.");
        return 1;
    }

    // /fix
    if (!strcmp(cmd, "/fix", true))
    {
        new vehicleid = GetPlayerVehicleID(playerid);
        if (vehicleid == 0)
        {
            SendClientMessage(playerid, COLOR_RED, "Kamu harus berada di dalam kendaraan.");
            return 1;
        }
        RepairVehicle(vehicleid);
        SetVehicleHealth(vehicleid, 1000.0);
        SendClientMessage(playerid, COLOR_CYAN, "Kendaraan berhasil diperbaiki.");
        return 1;
    }

    // /spawn
    if (!strcmp(cmd, "/spawn", true))
    {
        TeleportPlayer(playerid, SPAWN_X, SPAWN_Y, SPAWN_Z, SPAWN_A, 0, 0);
        SendClientMessage(playerid, COLOR_CYAN, "Kamu kembali ke lokasi spawn.");
        return 1;
    }

    // /lokasi
    if (!strcmp(cmd, "/lokasi", true))
    {
        ShowPlayerDialog(playerid, DIALOG_LOKASI, DIALOG_STYLE_LIST, "ANVES FREEROAM - Lokasi",
            "Los Santos Airport\nGrove Street\nMount Chiliad\nLas Venturas\nSan Fierro\nArea 69",
            "Pergi", "Batal");
        return 1;
    }

    // /goto
    if (!strcmp(cmd, "/goto", true))
    {
        if (params[0] != EOS)
        {
            new targetid = FindPlayerTarget(params);
            if (targetid == INVALID_PLAYER_ID)
            {
                SendClientMessage(playerid, COLOR_RED, "Pemain tidak ditemukan. Gunakan: /goto [ID atau nama]");
                return 1;
            }
            if (targetid == playerid)
            {
                SendClientMessage(playerid, COLOR_RED, "Kamu tidak bisa teleport ke dirimu sendiri.");
                return 1;
            }
            new Float:tx, Float:ty, Float:tz;
            GetPlayerPos(targetid, tx, ty, tz);
            TeleportPlayer(playerid, tx + 2.0, ty, tz + 0.5, 0.0, GetPlayerInterior(targetid), GetPlayerVirtualWorld(targetid));
            SendClientMessage(playerid, COLOR_CYAN, "Teleport ke pemain berhasil.");
            return 1;
        }

        new list[1024], line[48], name[MAX_PLAYER_NAME + 1], count = 0;
        list[0] = EOS;
        for (new i = 0; i < MAX_PLAYERS; i++)
        {
            if (!IsPlayerConnected(i) || i == playerid) continue;
            GetPlayerName(i, name, sizeof(name));
            format(line, sizeof(line), "%d - %s\n", i, name);
            strcat(list, line);
            count++;
        }
        if (count == 0)
        {
            SendClientMessage(playerid, COLOR_RED, "Belum ada pemain lain yang online.");
            return 1;
        }
        ShowPlayerDialog(playerid, DIALOG_GOTO, DIALOG_STYLE_LIST, "ANVES FREEROAM - Teleport ke Pemain", list, "Pergi", "Batal");
        return 1;
    }

    // /car
    if (!strcmp(cmd, "/car", true))
    {
        if (params[0] == EOS)
        {
            g_CarModel[playerid] = 411;
            ShowCarPreviewDialog(playerid);
            return 1;
        }
        new modelid = strval(params);
        if (modelid < 400 || modelid > 611)
        {
            SendClientMessage(playerid, COLOR_RED, "Gunakan: /car [model ID 400-611]. Contoh: /car 411");
            return 1;
        }
        SpawnPlayerVehicle(playerid, modelid);
        return 1;
    }

    // /skin
    if (!strcmp(cmd, "/skin", true))
    {
        if (params[0] == EOS)
        {
            g_SkinPreview[playerid] = g_Skin[playerid];
            ShowSkinPreviewDialog(playerid);
            return 1;
        }
        new skinid = strval(params);
        if (!IsValidSkin(skinid))
        {
            SendClientMessage(playerid, COLOR_RED, "Gunakan: /skin [ID skin 0-311, kecuali 74]. Contoh: /skin 23");
            return 1;
        }
        g_Skin[playerid] = skinid;
        SetPlayerSkin(playerid, skinid);
        SendClientMessage(playerid, COLOR_CYAN, "Skin berhasil diganti.");
        return 1;
    }

    // /tune
    if (!strcmp(cmd, "/tune", true))
    {
        if (!GetTuneVehicle(playerid)) return 1;
        ShowTuneDialog(playerid);
        return 1;
    }

    // /color
    if (!strcmp(cmd, "/color", true) || !strcmp(cmd, "/warna", true))
    {
        new vehicleid = GetTuneVehicle(playerid);
        if (!vehicleid) return 1;
        if (params[0] == EOS)
        {
            ShowColorDialog(playerid);
            return 1;
        }
        new c1 = strval(params), c2 = c1;
        new sp = strfind(params, " ");
        if (sp != -1) c2 = strval(params[sp + 1]);
        if (c1 < 0 || c1 > 255 || c2 < 0 || c2 > 255)
        {
            SendClientMessage(playerid, COLOR_RED, "Gunakan: /color [ID1] [ID2], ID warna 0-255. Contoh: /color 3 1");
            return 1;
        }
        SetVehColors(vehicleid, c1, c2);
        SendClientMessage(playerid, COLOR_CYAN, "Warna kendaraan berhasil diganti.");
        return 1;
    }

    // /neon
    if (!strcmp(cmd, "/neon", true))
    {
        new vehicleid = GetTuneVehicle(playerid);
        if (!vehicleid) return 1;
        if (params[0] == EOS)
        {
            ShowNeonDialog(playerid);
            return 1;
        }
        if (!strcmp(params, "off", true) || !strcmp(params, "lepas", true))
        {
            RemoveVehicleNeon(vehicleid);
            SendClientMessage(playerid, COLOR_CYAN, "Neon dilepas.");
            return 1;
        }
        new idx = strval(params) - 1;
        if (idx < 0 || idx > 5)
        {
            SendClientMessage(playerid, COLOR_RED, "Gunakan: /neon [1-6] atau /neon off. 1 Merah, 2 Biru, 3 Hijau, 4 Kuning, 5 Pink, 6 Putih");
            return 1;
        }
        ApplyVehicleNeon(vehicleid, idx);
        SendClientMessage(playerid, COLOR_CYAN, "Neon berhasil dipasang.");
        return 1;
    }

    // /savecar
    if (!strcmp(cmd, "/savecar", true))
    {
        new vehicleid = GetTuneVehicle(playerid);
        if (!vehicleid) return 1;
        CaptureCar(playerid, vehicleid);
        if (SaveCarFile(playerid)) SendClientMessage(playerid, COLOR_GREEN, "Modifikasi kendaraan berhasil disimpan. Pakai /loadcar atau spawn model yang sama.");
        else SendClientMessage(playerid, COLOR_RED, "Modifikasi tersimpan sementara, tetapi gagal menulis ke file server.");
        return 1;
    }

    // /loadcar
    if (!strcmp(cmd, "/loadcar", true))
    {
        if (!g_HasSaved[playerid])
        {
            SendClientMessage(playerid, COLOR_RED, "Kamu belum punya modifikasi tersimpan. Gunakan /savecar dulu.");
            return 1;
        }
        new vehicleid = GetTuneVehicle(playerid);
        if (!vehicleid) return 1;
        if (GetVehicleModel(vehicleid) != g_SavedCar[playerid][0])
        {
            new msg[96];
            format(msg, sizeof(msg), "Modifikasi tersimpan untuk model %d. Spawn model itu lebih dulu: /car %d", g_SavedCar[playerid][0], g_SavedCar[playerid][0]);
            SendClientMessage(playerid, COLOR_RED, msg);
            return 1;
        }
        ApplySavedCar(playerid, vehicleid);
        SendClientMessage(playerid, COLOR_GREEN, "Modifikasi tersimpan berhasil dipasang.");
        return 1;
    }

    SendClientMessage(playerid, COLOR_RED, "Command tidak dikenal. Ketik /help untuk daftar command.");
    return 1;
}

// ---------------------------------------------------------------------------
// Dialog
// ---------------------------------------------------------------------------
public OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    // ----- Preview kendaraan -----
    if (dialogid == DIALOG_CAR_PREVIEW)
    {
        if (!response)
        {
            HidePreview(playerid);
            return 1;
        }
        switch (listitem)
        {
            case 0: g_CarModel[playerid] = StepModel(g_CarModel[playerid], 1);
            case 1: g_CarModel[playerid] = StepModel(g_CarModel[playerid], -1);
            case 2:
            {
                for (new i = 0; i < 10; i++) g_CarModel[playerid] = StepModel(g_CarModel[playerid], 1);
            }
            case 3:
            {
                for (new i = 0; i < 10; i++) g_CarModel[playerid] = StepModel(g_CarModel[playerid], -1);
            }
            case 4:
            {
                new next = g_Popular[0];
                for (new i = 0; i < sizeof(g_Popular); i++)
                {
                    if (g_Popular[i] > g_CarModel[playerid])
                    {
                        next = g_Popular[i];
                        break;
                    }
                }
                g_CarModel[playerid] = next;
            }
            case 5:
            {
                ShowPlayerDialog(playerid, DIALOG_CAR_INPUT, DIALOG_STYLE_INPUT, "Masukkan ID Model",
                    "Ketik ID model kendaraan (400 - 611):", "Lihat", "Kembali");
                return 1;
            }
            case 6:
            {
                HidePreview(playerid);
                SpawnPlayerVehicle(playerid, g_CarModel[playerid]);
                return 1;
            }
        }
        ShowCarPreviewDialog(playerid);
        return 1;
    }

    if (dialogid == DIALOG_CAR_INPUT)
    {
        if (response)
        {
            new modelid = strval(inputtext);
            if (modelid >= 400 && modelid <= 611) g_CarModel[playerid] = modelid;
            else SendClientMessage(playerid, COLOR_RED, "ID model harus antara 400 dan 611.");
        }
        ShowCarPreviewDialog(playerid);
        return 1;
    }

    // ----- Preview skin -----
    if (dialogid == DIALOG_SKIN_PREVIEW)
    {
        if (!response)
        {
            HidePreview(playerid);
            return 1;
        }
        switch (listitem)
        {
            case 0: g_SkinPreview[playerid] = StepSkin(g_SkinPreview[playerid], 1);
            case 1: g_SkinPreview[playerid] = StepSkin(g_SkinPreview[playerid], -1);
            case 2:
            {
                for (new i = 0; i < 10; i++) g_SkinPreview[playerid] = StepSkin(g_SkinPreview[playerid], 1);
            }
            case 3:
            {
                for (new i = 0; i < 10; i++) g_SkinPreview[playerid] = StepSkin(g_SkinPreview[playerid], -1);
            }
            case 4:
            {
                ShowPlayerDialog(playerid, DIALOG_SKIN_INPUT, DIALOG_STYLE_INPUT, "Masukkan ID Skin",
                    "Ketik ID skin (0 - 311, kecuali 74):", "Lihat", "Kembali");
                return 1;
            }
            case 5:
            {
                g_Skin[playerid] = g_SkinPreview[playerid];
                SetPlayerSkin(playerid, g_Skin[playerid]);
                HidePreview(playerid);
                SendClientMessage(playerid, COLOR_CYAN, "Skin pilihan berhasil dipakai.");
                return 1;
            }
        }
        ShowSkinPreviewDialog(playerid);
        return 1;
    }

    if (dialogid == DIALOG_SKIN_INPUT)
    {
        if (response)
        {
            new skinid = strval(inputtext);
            if (IsValidSkin(skinid) && (skinid != 0 || inputtext[0] == '0')) g_SkinPreview[playerid] = skinid;
            else SendClientMessage(playerid, COLOR_RED, "ID skin harus antara 0 dan 311 (kecuali 74).");
        }
        ShowSkinPreviewDialog(playerid);
        return 1;
    }

    // ----- Senjata -----
    if (dialogid == DIALOG_WEAPONS)
    {
        if (!response) return 1;
        if (listitem < 0 || listitem >= sizeof(g_WeaponIDs)) return 1;
        GivePlayerWeapon(playerid, g_WeaponIDs[listitem], 500);
        SendClientMessage(playerid, COLOR_CYAN, "Senjata berhasil diberikan.");
        return 1;
    }

    // ----- Lokasi -----
    if (dialogid == DIALOG_LOKASI)
    {
        if (!response) return 1;
        switch (listitem)
        {
            case 0: TeleportPlayer(playerid, 1685.0, -2333.0, 13.5, 0.0, 0, 0);
            case 1: TeleportPlayer(playerid, 2495.0, -1668.0, 13.3, 0.0, 0, 0);
            case 2: TeleportPlayer(playerid, -2329.0, -1623.0, 483.7, 0.0, 0, 0);
            case 3: TeleportPlayer(playerid, 1690.0, 1447.0, 10.7, 0.0, 0, 0);
            case 4: TeleportPlayer(playerid, -1980.0, 137.0, 27.7, 0.0, 0, 0);
            case 5: TeleportPlayer(playerid, 213.0, 1875.0, 13.1, 0.0, 0, 0);
            default: return 1;
        }
        SendClientMessage(playerid, COLOR_CYAN, "Teleport berhasil.");
        return 1;
    }

    // ----- Goto pemain (daftar) -----
    if (dialogid == DIALOG_GOTO)
    {
        if (!response) return 1;
        new targetid = strval(inputtext);
        if (targetid < 0 || targetid >= MAX_PLAYERS || !IsPlayerConnected(targetid) || targetid == playerid)
        {
            SendClientMessage(playerid, COLOR_RED, "Pemain itu sudah tidak tersedia.");
            return 1;
        }
        new Float:tx, Float:ty, Float:tz;
        GetPlayerPos(targetid, tx, ty, tz);
        TeleportPlayer(playerid, tx + 2.0, ty, tz + 0.5, 0.0, GetPlayerInterior(targetid), GetPlayerVirtualWorld(targetid));
        SendClientMessage(playerid, COLOR_CYAN, "Teleport ke pemain berhasil.");
        return 1;
    }

    // ----- Menu tuning -----
    if (dialogid == DIALOG_TUNE)
    {
        if (!response) return 1;
        new vehicleid = GetTuneVehicle(playerid);
        if (!vehicleid) return 1;

        if (listitem == 0)
        {
            ShowColorDialog(playerid);
            return 1;
        }
        if (listitem >= 1 && listitem <= 9)
        {
            g_ModSlot[playerid] = g_TuneSlot[listitem];
            ShowModDialog(playerid, vehicleid);
            return 1;
        }
        if (listitem == 10)
        {
            ShowNeonDialog(playerid);
            return 1;
        }
        if (listitem == 11)
        {
            ShowPerfDialog(playerid);
            return 1;
        }
        if (listitem == 12)
        {
            CaptureCar(playerid, vehicleid);
            if (SaveCarFile(playerid)) SendClientMessage(playerid, COLOR_GREEN, "Modifikasi kendaraan berhasil disimpan.");
            else SendClientMessage(playerid, COLOR_RED, "Modifikasi tersimpan sementara, tetapi gagal menulis ke file server.");
            ShowTuneDialog(playerid);
            return 1;
        }
        if (listitem == 13)
        {
            RemoveAllMods(vehicleid);
            for (new s = 0; s < 14; s++) g_ModCur[playerid][s] = 0;
            SendClientMessage(playerid, COLOR_CYAN, "Semua modifikasi komponen dan neon dilepas.");
            ShowTuneDialog(playerid);
            return 1;
        }
        return 1;
    }

    // ----- Pilih komponen berikutnya/sebelumnya -----
    if (dialogid == DIALOG_MOD)
    {
        if (!response) return 1;
        new vehicleid = GetTuneVehicle(playerid);
        if (!vehicleid) return 1;
        new slot = g_ModSlot[playerid];

        switch (listitem)
        {
            case 0, 1:
            {
                new dir = (listitem == 0) ? 1 : -1;
                if (!CycleVehicleComponent(vehicleid, slot, dir, g_ModCur[playerid][slot]))
                {
                    SendClientMessage(playerid, COLOR_RED, "Tidak ada komponen jenis ini yang cocok untuk kendaraanmu.");
                }
            }
            case 2:
            {
                new comp = GetVehicleComponentInSlot(vehicleid, slot);
                if (comp >= 1000) RemoveVehicleComponent(vehicleid, comp);
                g_ModCur[playerid][slot] = 0;
            }
            case 3:
            {
                ShowTuneDialog(playerid);
                return 1;
            }
        }
        ShowModDialog(playerid, vehicleid);
        return 1;
    }

    // ----- Performa -----
    if (dialogid == DIALOG_PERF)
    {
        if (!response) return 1;
        new vehicleid = GetTuneVehicle(playerid);
        if (!vehicleid) return 1;
        new bool:ok = true;

        switch (listitem)
        {
            case 0: ok = (AddVehicleComponent(vehicleid, 1009) != 0);
            case 1: ok = (AddVehicleComponent(vehicleid, 1008) != 0);
            case 2: ok = (AddVehicleComponent(vehicleid, 1010) != 0);
            case 3: ok = (AddVehicleComponent(vehicleid, 1087) != 0);
            case 4: ok = (AddVehicleComponent(vehicleid, 1086) != 0);
            case 5: SetVehicleHealth(vehicleid, 1000.0);
            case 6:
            {
                ShowTuneDialog(playerid);
                return 1;
            }
            default: return 1;
        }
        if (ok) SendClientMessage(playerid, COLOR_CYAN, "Upgrade berhasil dipasang.");
        else SendClientMessage(playerid, COLOR_RED, "Komponen ini tidak cocok untuk model kendaraanmu.");
        ShowPerfDialog(playerid);
        return 1;
    }

    // ----- Warna -----
    if (dialogid == DIALOG_COLOR)
    {
        if (!response) return 1;
        new vehicleid = GetTuneVehicle(playerid);
        if (!vehicleid) return 1;
        if (listitem >= 0 && listitem <= 5)
        {
            SetVehColors(vehicleid, g_ColorIDs[listitem], g_ColorIDs[listitem]);
            SendClientMessage(playerid, COLOR_CYAN, "Warna kendaraan berhasil diganti.");
            ShowColorDialog(playerid);
            return 1;
        }
        if (listitem == 6)
        {
            ShowPlayerDialog(playerid, DIALOG_COLOR_INPUT, DIALOG_STYLE_INPUT, "Warna Sendiri",
                "Ketik ID warna 0-255. Boleh dua warna, contoh: 3 1", "Pasang", "Kembali");
            return 1;
        }
        return 1;
    }

    if (dialogid == DIALOG_COLOR_INPUT)
    {
        if (!response)
        {
            ShowColorDialog(playerid);
            return 1;
        }
        new vehicleid = GetTuneVehicle(playerid);
        if (!vehicleid) return 1;
        new c1 = strval(inputtext), c2 = c1;
        new sp = strfind(inputtext, " ");
        if (sp != -1) c2 = strval(inputtext[sp + 1]);
        if (c1 < 0 || c1 > 255 || c2 < 0 || c2 > 255)
        {
            SendClientMessage(playerid, COLOR_RED, "ID warna harus antara 0 dan 255.");
        }
        else
        {
            SetVehColors(vehicleid, c1, c2);
            SendClientMessage(playerid, COLOR_CYAN, "Warna kendaraan berhasil diganti.");
        }
        ShowColorDialog(playerid);
        return 1;
    }

    // ----- Neon -----
    if (dialogid == DIALOG_NEON)
    {
        if (!response) return 1;
        new vehicleid = GetTuneVehicle(playerid);
        if (!vehicleid) return 1;
        if (listitem >= 0 && listitem <= 5)
        {
            ApplyVehicleNeon(vehicleid, listitem);
            new msg[64];
            format(msg, sizeof(msg), "Neon %s berhasil dipasang.", g_NeonNames[listitem]);
            SendClientMessage(playerid, COLOR_CYAN, msg);
        }
        else if (listitem == 6)
        {
            RemoveVehicleNeon(vehicleid);
            SendClientMessage(playerid, COLOR_CYAN, "Neon dilepas.");
        }
        ShowNeonDialog(playerid);
        return 1;
    }

    return 0;
}
