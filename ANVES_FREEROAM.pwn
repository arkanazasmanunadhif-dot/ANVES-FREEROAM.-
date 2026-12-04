#include <a_samp>

#define DIALOG_WEAPONS       1000
#define DIALOG_HELP          1001
#define DIALOG_TELEPORT      1002
#define DIALOG_CAR_PREVIEW   1100
#define DIALOG_SKIN_PREVIEW  1101
#define DIALOG_TUNE          1102

#define COLOR_WHITE  0xFFFFFFFF
#define COLOR_CYAN   0x33CCFFFF
#define COLOR_RED    0xFF6666FF

new const Float:g_SpawnX = 1685.0;
new const Float:g_SpawnY = -2333.0;
new const Float:g_SpawnZ = 13.5;
new const Float:g_SpawnA = 0.0;

new g_CarPreviewModel[MAX_PLAYERS];
new g_SkinPreviewModel[MAX_PLAYERS];
new PlayerText:g_PreviewTD[MAX_PLAYERS];
new bool:g_PreviewVisible[MAX_PLAYERS];

stock ShowPreview(playerid, modelid)
{
    if (g_PreviewTD[playerid] == PlayerText:INVALID_TEXT_DRAW)
    {
        g_PreviewTD[playerid] = CreatePlayerTextDraw(playerid, 320.0, 135.0, "_");
        PlayerTextDrawFont(playerid, g_PreviewTD[playerid], 5);
        PlayerTextDrawLetterSize(playerid, g_PreviewTD[playerid], 0.5, 1.0);
        PlayerTextDrawTextSize(playerid, g_PreviewTD[playerid], 115.0, 135.0);
        PlayerTextDrawSetOutline(playerid, g_PreviewTD[playerid], 0);
        PlayerTextDrawSetShadow(playerid, g_PreviewTD[playerid], 0);
        PlayerTextDrawBackgroundColor(playerid, g_PreviewTD[playerid], 0x00000000);
        PlayerTextDrawColor(playerid, g_PreviewTD[playerid], COLOR_WHITE);
    }
    PlayerTextDrawSetPreviewModel(playerid, g_PreviewTD[playerid], modelid);
    PlayerTextDrawSetPreviewRot(playerid, g_PreviewTD[playerid], -10.0, 0.0, -20.0, 1.0);
    PlayerTextDrawShow(playerid, g_PreviewTD[playerid]);
    g_PreviewVisible[playerid] = true;
    return 1;
}

stock HidePreview(playerid)
{
    if (g_PreviewTD[playerid] != PlayerText:INVALID_TEXT_DRAW)
    {
        PlayerTextDrawHide(playerid, g_PreviewTD[playerid]);
        PlayerTextDrawDestroy(playerid, g_PreviewTD[playerid]);
        g_PreviewTD[playerid] = PlayerText:INVALID_TEXT_DRAW;
    }
    g_PreviewVisible[playerid] = false;
    return 1;
}

stock ShowCarPreviewDialog(playerid)
{
    new title[64], body[160];
    format(title, sizeof(title), "Preview Kendaraan - Model %d", g_CarPreviewModel[playerid]);
    format(body, sizeof(body), "Model berikutnya\nModel sebelumnya\nSpawn kendaraan ini\nTutup preview");
    ShowPlayerDialog(playerid, DIALOG_CAR_PREVIEW, DIALOG_STYLE_LIST, title, body, "Pilih", "Tutup");
    ShowPreview(playerid, g_CarPreviewModel[playerid]);
    return 1;
}

stock ShowSkinPreviewDialog(playerid)
{
    new title[64], body[160];
    format(title, sizeof(title), "Preview Skin - ID %d", g_SkinPreviewModel[playerid]);
    format(body, sizeof(body), "Skin berikutnya\nSkin sebelumnya\nPakai skin ini\nTutup preview");
    ShowPlayerDialog(playerid, DIALOG_SKIN_PREVIEW, DIALOG_STYLE_LIST, title, body, "Pilih", "Tutup");
    ShowPreview(playerid, g_SkinPreviewModel[playerid]);
    return 1;
}

stock SpawnPlayerVehicle(playerid, modelid)
{
    new Float:x, Float:y, Float:z, Float:a;
    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, a);
    new vehicleid = CreateVehicle(modelid, x + 3.0, y, z, a, -1, -1, 300);
    if (vehicleid == INVALID_VEHICLE_ID)
        return SendClientMessage(playerid, COLOR_RED, "Kendaraan gagal dibuat. Slot kendaraan server mungkin penuh."), 0;
    PutPlayerInVehicle(playerid, vehicleid, 0);
    SendClientMessage(playerid, COLOR_CYAN, "Kendaraan berhasil di-spawn. Selamat berkendara!");
    return 1;
}

public OnGameModeInit()
{
    SetGameModeText("ANVES FREEROAM | Indonesia");
    ShowPlayerMarkers(PLAYER_MARKERS_MODE_GLOBAL);
    ShowNameTags(1);
    SetWorldTime(12);
    SetWeather(10);
    UsePlayerPedAnims();
    AddPlayerClass(0, g_SpawnX, g_SpawnY, g_SpawnZ, g_SpawnA, 0, 0, 0, 0, 0, 0);
    print("[ANVES FREEROAM] Gamemode berhasil dimuat.");
    return 1;
}

public OnPlayerConnect(playerid)
{
    g_PreviewTD[playerid] = PlayerText:INVALID_TEXT_DRAW;
    g_PreviewVisible[playerid] = false;
    g_CarPreviewModel[playerid] = 411;
    g_SkinPreviewModel[playerid] = 0;
    SendClientMessage(playerid, COLOR_CYAN, "Selamat datang di ANVES FREEROAM!");
    SendClientMessage(playerid, COLOR_WHITE, "Ketik /help untuk melihat command. Selamat bermain!");
    return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
    #pragma unused reason
    HidePreview(playerid);
    return 1;
}

public OnPlayerSpawn(playerid)
{
    SetPlayerPos(playerid, g_SpawnX, g_SpawnY, g_SpawnZ);
    SetPlayerFacingAngle(playerid, g_SpawnA);
    SetCameraBehindPlayer(playerid);
    SetPlayerHealth(playerid, 100.0);
    SetPlayerArmour(playerid, 0.0);
    return 1;
}

public OnPlayerCommandText(playerid, cmdtext[])
{
    if (!strcmp(cmdtext, "/help", true) || !strcmp(cmdtext, "/commands", true))
    {
        ShowPlayerDialog(playerid, DIALOG_HELP, DIALOG_STYLE_MSGBOX,
            "ANVES FREEROAM - Bantuan",
            "/car - Preview dan pilih kendaraan\n/car [model ID] - Spawn langsung\n/skin - Preview dan pilih skin\n/skin [ID] - Ganti skin langsung\n/weapon - Menu senjata\n/takeweapon - Hapus semua senjata\n/heal - Pulihkan darah dan armor\n/fix - Perbaiki kendaraan\n/tune - Tune kendaraan di mana saja\n/goto - Menu teleport\n/spawn - Kembali ke spawn\n/help - Bantuan command",
            "Tutup", "");
        return 1;
    }

    if (!strcmp(cmdtext, "/weapon", true) || !strcmp(cmdtext, "/weapons", true))
    {
        ShowPlayerDialog(playerid, DIALOG_WEAPONS, DIALOG_STYLE_LIST,
            "ANVES FREEROAM - Pilih Senjata",
            "Brass Knuckles\nGolf Club\nNightstick\nKnife\nBaseball Bat\nShovel\nPool Cue\nKatana\nChainsaw\nGrenade\nTear Gas\nMolotov\n9mm\nSilenced 9mm\nDesert Eagle\nShotgun\nSawnoff Shotgun\nCombat Shotgun\nMicro SMG\nMP5\nAK-47\nM4\nRifle\nSniper Rifle\nRPG\nFlamethrower\nMinigun",
            "Ambil", "Batal");
        return 1;
    }

    if (!strcmp(cmdtext, "/takeweapon", true))
    {
        ResetPlayerWeapons(playerid);
        SendClientMessage(playerid, COLOR_CYAN, "Semua senjata sudah dihapus.");
        return 1;
    }

    if (!strcmp(cmdtext, "/heal", true))
    {
        SetPlayerHealth(playerid, 100.0);
        SetPlayerArmour(playerid, 100.0);
        SendClientMessage(playerid, COLOR_CYAN, "Darah dan armor berhasil dipulihkan.");
        return 1;
    }

    if (!strcmp(cmdtext, "/fix", true))
    {
        if (!IsPlayerInAnyVehicle(playerid))
            return SendClientMessage(playerid, COLOR_RED, "Kamu harus berada di dalam kendaraan."), 1;
        RepairVehicle(GetPlayerVehicleID(playerid));
        SendClientMessage(playerid, COLOR_CYAN, "Kendaraan berhasil diperbaiki.");
        return 1;
    }

    if (!strcmp(cmdtext, "/tune", true))
    {
        if (!IsPlayerInAnyVehicle(playerid))
            return SendClientMessage(playerid, COLOR_RED, "Masuk ke kendaraan dulu. Kamu bisa tune dari lokasi mana saja."), 1;
        ShowPlayerDialog(playerid, DIALOG_TUNE, DIALOG_STYLE_LIST, "ANVES FREEROAM - Vehicle Tuning",
            "Warna merah\nWarna biru\nWarna hitam\nWarna putih\nNitro\nHydraulics\nVelg custom\nSpoiler\nKnalpot\nSide skirt\nRoof scoop",
            "Pasang", "Batal");
        return 1;
    }

    if (!strcmp(cmdtext, "/spawn", true))
    {
        SetPlayerPos(playerid, g_SpawnX, g_SpawnY, g_SpawnZ);
        SetPlayerFacingAngle(playerid, g_SpawnA);
        SetPlayerInterior(playerid, 0);
        SetPlayerVirtualWorld(playerid, 0);
        SetCameraBehindPlayer(playerid);
        SendClientMessage(playerid, COLOR_CYAN, "Kamu kembali ke lokasi spawn.");
        return 1;
    }

    if (!strcmp(cmdtext, "/goto", true))
    {
        ShowPlayerDialog(playerid, DIALOG_TELEPORT, DIALOG_STYLE_LIST, "ANVES FREEROAM - Teleport",
            "Los Santos Airport\nGrove Street\nMount Chiliad\nLas Venturas\nSan Fierro\nArea 69", "Pergi", "Batal");
        return 1;
    }

    if (!strcmp(cmdtext, "/car", true))
    {
        g_CarPreviewModel[playerid] = 411;
        ShowCarPreviewDialog(playerid);
        return 1;
    }

    if (!strcmp(cmdtext, "/car ", true, 5))
    {
        new modelid = strval(cmdtext[5]);
        if (modelid < 400 || modelid > 611)
            return SendClientMessage(playerid, COLOR_RED, "Gunakan: /car [model ID 400-611]. Contoh: /car 411"), 1;
        SpawnPlayerVehicle(playerid, modelid);
        return 1;
    }

    if (!strcmp(cmdtext, "/skin", true))
    {
        g_SkinPreviewModel[playerid] = GetPlayerSkin(playerid);
        ShowSkinPreviewDialog(playerid);
        return 1;
    }

    if (!strcmp(cmdtext, "/skin ", true, 6))
    {
        new skinid = strval(cmdtext[6]);
        if (skinid < 0 || skinid > 311)
            return SendClientMessage(playerid, COLOR_RED, "Gunakan: /skin [ID skin 0-311]. Contoh: /skin 23"), 1;
        SetPlayerSkin(playerid, skinid);
        SendClientMessage(playerid, COLOR_CYAN, "Skin berhasil diganti.");
        return 1;
    }
    return 0;
}

public OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    #pragma unused inputtext
    if (dialogid == DIALOG_CAR_PREVIEW)
    {
        if (!response || listitem == 3) { HidePreview(playerid); return 1; }
        if (listitem == 0)
        {
            g_CarPreviewModel[playerid]++;
            if (g_CarPreviewModel[playerid] > 611) g_CarPreviewModel[playerid] = 400;
        }
        else if (listitem == 1)
        {
            g_CarPreviewModel[playerid]--;
            if (g_CarPreviewModel[playerid] < 400) g_CarPreviewModel[playerid] = 611;
        }
        else if (listitem == 2)
        {
            HidePreview(playerid);
            SpawnPlayerVehicle(playerid, g_CarPreviewModel[playerid]);
            return 1;
        }
        ShowCarPreviewDialog(playerid);
        return 1;
    }

    if (dialogid == DIALOG_SKIN_PREVIEW)
    {
        if (!response || listitem == 3) { HidePreview(playerid); return 1; }
        if (listitem == 0)
        {
            g_SkinPreviewModel[playerid]++;
            if (g_SkinPreviewModel[playerid] > 311) g_SkinPreviewModel[playerid] = 0;
        }
        else if (listitem == 1)
        {
            g_SkinPreviewModel[playerid]--;
            if (g_SkinPreviewModel[playerid] < 0) g_SkinPreviewModel[playerid] = 311;
        }
        else if (listitem == 2)
        {
            SetPlayerSkin(playerid, g_SkinPreviewModel[playerid]);
            HidePreview(playerid);
            SendClientMessage(playerid, COLOR_CYAN, "Skin pilihan berhasil dipakai.");
            return 1;
        }
        ShowSkinPreviewDialog(playerid);
        return 1;
    }

    if (!response) return 1;

    if (dialogid == DIALOG_WEAPONS)
    {
        new weaponid;
        switch (listitem)
        {
            case 0: weaponid = 1;
            case 1: weaponid = 2;
            case 2: weaponid = 3;
            case 3: weaponid = 4;
            case 4: weaponid = 5;
            case 5: weaponid = 6;
            case 6: weaponid = 7;
            case 7: weaponid = 8;
            case 8: weaponid = 9;
            case 9: weaponid = 16;
            case 10: weaponid = 17;
            case 11: weaponid = 18;
            case 12: weaponid = 22;
            case 13: weaponid = 23;
            case 14: weaponid = 24;
            case 15: weaponid = 25;
            case 16: weaponid = 26;
            case 17: weaponid = 27;
            case 18: weaponid = 28;
            case 19: weaponid = 29;
            case 20: weaponid = 30;
            case 21: weaponid = 31;
            case 22: weaponid = 33;
            case 23: weaponid = 34;
            case 24: weaponid = 35;
            case 25: weaponid = 37;
            case 26: weaponid = 38;
            default: return 1;
        }
        GivePlayerWeapon(playerid, weaponid, 500);
        SendClientMessage(playerid, COLOR_CYAN, "Senjata berhasil diberikan.");
        return 1;
    }

    if (dialogid == DIALOG_TUNE)
    {
        if (!IsPlayerInAnyVehicle(playerid))
            return SendClientMessage(playerid, COLOR_RED, "Kamu harus tetap berada di kendaraan untuk tuning."), 1;
        new vehicleid = GetPlayerVehicleID(playerid);
        new bool:success = true;
        switch (listitem)
        {
            case 0: ChangeVehicleColor(vehicleid, 3, 3);
            case 1: ChangeVehicleColor(vehicleid,  79, 79);
            case 2: ChangeVehicleColor(vehicleid, 0, 0);
            case 3: ChangeVehicleColor(vehicleid, 1, 1);
            case 4: success = (AddVehicleComponent(vehicleid, 1010) != 0);
            case 5: success = (AddVehicleComponent(vehicleid, 1087) != 0);
            case 6: success = (AddVehicleComponent(vehicleid, 1073) != 0);
            case 7: success = (AddVehicleComponent(vehicleid, 1000) != 0);
            case 8: success = (AddVehicleComponent(vehicleid, 1018) != 0);
            case 9: success = (AddVehicleComponent(vehicleid, 1026) != 0);
            case 10: success = (AddVehicleComponent(vehicleid, 1032) != 0);
            default: return 1;
        }
        if (success) SendClientMessage(playerid, COLOR_CYAN, "Tuning berhasil dipasang. Modifikasi berlaku pada kendaraan ini.");
        else SendClientMessage(playerid, COLOR_RED, "Komponen ini tidak cocok untuk model kendaraanmu.");
        return 1;
    }

    if (dialogid == DIALOG_TELEPORT)
    {
        switch (listitem)
        {
            case 0: SetPlayerPos(playerid, 1685.0, -2333.0, 13.5);
            case 1: SetPlayerPos(playerid, 2495.0, -1668.0, 13.3);
            case 2: SetPlayerPos(playerid, -2329.0, -1623.0, 483.7);
            case 3: SetPlayerPos(playerid, 1690.0, 1447.0, 10.7);
            case 4: SetPlayerPos(playerid, -1980.0, 137.0, 27.7);
            case 5: SetPlayerPos(playerid, 268.0, 1887.0, -30.0);
        }
        SetPlayerInterior(playerid, 0);
        SetPlayerVirtualWorld(playerid, 0);
        SetCameraBehindPlayer(playerid);
        SendClientMessage(playerid, COLOR_CYAN, "Teleport berhasil.");
        return 1;
    }
    return 0;
}
