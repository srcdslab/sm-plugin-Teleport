#pragma semicolon 1

#include <sourcemod>
#include <sdktools>
#include <multicolors>

#pragma newdecls required

public Plugin myinfo =
{
	name 		= "Teleport Commands",
	author		= "Obus",
	description	= "Adds commands to teleport clients.",
	version		= "1.3.11",
	url			= "https://github.com/CSSZombieEscape/sm-plugins/blob/master/Teleport/"
}

public void OnPluginStart()
{
	LoadTranslations("common.phrases");
	LoadTranslations("Teleport.phrases");

	RegAdminCmd("sm_bring", Command_Bring, ADMFLAG_GENERIC, "Brings a client to your position.");
	RegAdminCmd("sm_goto", Command_Goto, ADMFLAG_GENERIC, "Teleport to a client.");
	RegAdminCmd("sm_send", Command_Send, ADMFLAG_GENERIC, "Send a client to another client.");
	RegAdminCmd("sm_tpaim", Command_TpAim, ADMFLAG_GENERIC, "Teleport a client to your aimpoint.");
}

public Action Command_Bring(int client, int argc)
{
	if (!client)
	{
		ReplyToCommand(client, "[SM] %t", "Command is in-game only");
		return Plugin_Handled;
	}

	if (argc < 1)
	{
		CPrintToChat(client, "{green}[SM] {default}%t", "Bring Usage");
		return Plugin_Handled;
	}

	char sArgs[64];
	char sTargetName[MAX_TARGET_LENGTH];
	int iTargets[MAXPLAYERS];
	int iTargetCount;
	bool bIsML;

	GetCmdArg(1, sArgs, sizeof(sArgs));

	if ((iTargetCount = ProcessTargetString(sArgs, client, iTargets, MAXPLAYERS, COMMAND_FILTER_ALIVE | COMMAND_FILTER_NO_IMMUNITY, sTargetName, sizeof(sTargetName), bIsML)) <= 0)
	{
		ReplyToTargetError(client, iTargetCount);
		return Plugin_Handled;
	}

	float vecClientPos[3];

	GetClientAbsOrigin(client, vecClientPos);

	for (int i = 0; i < iTargetCount; i++)
	{
		TeleportEntity(iTargets[i], vecClientPos, NULL_VECTOR, NULL_VECTOR);
	}

	if (bIsML)
		CShowActivity2(client, "{green}[SM] {olive}", "%t", "Brought", sTargetName);
	else
		CShowActivity2(client, "{green}[SM] {olive}", "%t", "Brought", "_s", sTargetName);

	if (iTargetCount > 1)
		LogAction(client, -1, "\"%L\" brought \"%s\"", client, sTargetName);
	else
		LogAction(client, iTargets[0], "\"%L\" brought \"%L\"", client, iTargets[0]);

	return Plugin_Handled;
}

public Action Command_Goto(int client, int argc)
{
	if (!client)
	{
		ReplyToCommand(client, "[SM] %t", "Command is in-game only");
		return Plugin_Handled;
	}

	if (argc < 1)
	{
		CPrintToChat(client, "{green}[SM] {default}%t", "Goto Usage");
		return Plugin_Handled;
	}

	int iTarget;
	char sTarget[32];
	char sTargetName[MAX_TARGET_LENGTH];
	int iTargets[MAXPLAYERS];
	bool bIsML;

	GetCmdArg(1, sTarget, sizeof(sTarget));

	if (strcmp(sTarget, "@aim") == 0)
	{
		if (argc > 1)
		{
			char sOption[2];
			GetCmdArg(2, sOption, sizeof(sOption));

			if (StringToInt(sOption) <= 0)
			{
				float vecAimPoint[3];

				if (!TracePlayerAngles(client, vecAimPoint))
				{
					CPrintToChat(client, "{green}[SM] {default}%t", "Aimpoint Trace Failed");
					return Plugin_Handled;
				}

				TeleportEntity(client, vecAimPoint, NULL_VECTOR, NULL_VECTOR);

				CShowActivity2(client, "{green}[SM] {olive}", "%t", "Teleported To Aimpoint");
				LogAction(client, -1, "\"%L\" teleported to their aimpoint", client);

				return Plugin_Handled;
			}
		}

		int iAimTarget = GetClientAimTarget(client, true);

		if (iAimTarget == -1)
		{
			float vecAimPoint[3];

			if (!TracePlayerAngles(client, vecAimPoint))
			{
				CPrintToChat(client, "{green}[SM] {default}%t", "Aimpoint Trace Failed");
				return Plugin_Handled;
			}

			TeleportEntity(client, vecAimPoint, NULL_VECTOR, NULL_VECTOR);

			CShowActivity2(client, "{green}[SM] {olive}", "%t", "Teleported To Aimpoint");
			LogAction(client, -1, "\"%L\" teleported to their aimpoint", client);

			return Plugin_Handled;
		}
	}

	if ((iTarget = ProcessTargetString(sTarget, client, iTargets, MAXPLAYERS, COMMAND_FILTER_ALIVE | COMMAND_FILTER_NO_MULTI | COMMAND_FILTER_NO_IMMUNITY, sTargetName, sizeof(sTargetName), bIsML)) <= 0)
	{
		ReplyToTargetError(client, iTarget);
		return Plugin_Handled;
	}

	float vecTargetPos[3];

	GetClientAbsOrigin(iTargets[0], vecTargetPos);

	TeleportEntity(client, vecTargetPos, NULL_VECTOR, NULL_VECTOR);

	if (bIsML)
		CShowActivity2(client, "{green}[SM] {olive}", "%t", "Teleported To Target", sTargetName);
	else
		CShowActivity2(client, "{green}[SM] {olive}", "%t", "Teleported To Target", "_s", sTargetName);
	LogAction(client, iTargets[0], "\"%L\" teleported to \"%L\"", client, iTargets[0]);

	return Plugin_Handled;
}

public Action Command_Send(int client, int argc)
{
	if (argc < 2)
	{
		CReplyToCommand(client, "{green}[SM] {default}%t", "Send Usage");
		return Plugin_Handled;
	}

	char sArgs[32];
	char sTarget[32];
	char sTargetName[MAX_TARGET_LENGTH];
	int iTargets[MAXPLAYERS];
	int iTargetCount;
	bool bIsML;

	GetCmdArg(1, sArgs, sizeof(sArgs));
	GetCmdArg(2, sTarget, sizeof(sTarget));

	if ((iTargetCount = ProcessTargetString(sArgs, client, iTargets, MAXPLAYERS, COMMAND_FILTER_ALIVE | COMMAND_FILTER_NO_IMMUNITY, sTargetName, sizeof(sTargetName), bIsML)) <= 0)
	{
		ReplyToTargetError(client, iTargetCount);
		return Plugin_Handled;
	}

	if (strcmp(sTarget, "@aim") == 0)
	{
		if (!client)
		{
			ReplyToCommand(client, "[SM] %t", "Send Aim Console");
			return Plugin_Handled;
		}

		float vecAimPoint[3];

		if (!TracePlayerAngles(client, vecAimPoint))
		{
			CPrintToChat(client, "{green}[SM] {default}%t", "Aimpoint Trace Failed");
			return Plugin_Handled;
		}

		for (int i = 0; i < iTargetCount; i++)
		{
			TeleportEntity(iTargets[i], vecAimPoint, NULL_VECTOR, NULL_VECTOR);
		}

		if (bIsML)
			CShowActivity2(client, "{green}[SM] {olive}", "%t", "Teleported Target To Aimpoint", sTargetName);
		else
			CShowActivity2(client, "{green}[SM] {olive}", "%t", "Teleported Target To Aimpoint", "_s", sTargetName);

		if (iTargetCount > 1)
			LogAction(client, -1, "\"%L\" teleported target \"%s\" to their aimpoint", client, sTargetName);
		else
			LogAction(client, iTargets[0], "\"%L\" teleported target \"%L\" to their aimpoint", client, iTargets[0]);

		return Plugin_Handled;
	}

	char sTargetName2[MAX_TARGET_LENGTH];
	int iTargets2[MAXPLAYERS];
	int iTargetCount2;
	bool bIsML2;

	if ((iTargetCount2 = ProcessTargetString(sTarget, client, iTargets2, MAXPLAYERS, COMMAND_FILTER_ALIVE | COMMAND_FILTER_NO_MULTI | COMMAND_FILTER_NO_IMMUNITY, sTargetName2, sizeof(sTargetName2), bIsML2)) <= 0)
	{
		ReplyToTargetError(client, iTargetCount2);
		return Plugin_Handled;
	}

	float vecTargetPos[3];

	GetClientAbsOrigin(iTargets2[0], vecTargetPos);

	for (int i = 0; i < iTargetCount; i++)
	{
		TeleportEntity(iTargets[i], vecTargetPos, NULL_VECTOR, NULL_VECTOR);
	}

	if (bIsML && bIsML2)
		CShowActivity2(client, "{green}[SM] {olive}", "%t", "Teleported Target To Target", sTargetName, sTargetName2);
	else if (bIsML)
		CShowActivity2(client, "{green}[SM] {olive}", "%t", "Teleported Target To Target", sTargetName, "_s", sTargetName2);
	else if (bIsML2)
		CShowActivity2(client, "{green}[SM] {olive}", "%t", "Teleported Target To Target", "_s", sTargetName, sTargetName2);
	else
		CShowActivity2(client, "{green}[SM] {olive}", "%t", "Teleported Target To Target", "_s", sTargetName, "_s", sTargetName2);

	if (iTargetCount > 1)
		LogAction(client, -1, "\"%L\" teleported \"%s\" to \"%L\"", client, sTargetName, iTargets2[0]);
	else
		LogAction(client, iTargets[0], "\"%L\" teleported \"%L\" to \"%L\"", client, iTargets[0], iTargets2[0]);

	return Plugin_Handled;
}

public Action Command_TpAim(int client, int argc)
{
	if (!client)
	{
		ReplyToCommand(client, "[SM] %t", "Command is in-game only");
		return Plugin_Handled;
	}

	char sArgs[32];
	char sTargetName[MAX_TARGET_LENGTH];
	int iTargets[MAXPLAYERS];
	int iTargetCount;
	bool bIsML;

	GetCmdArg(1, sArgs, sizeof(sArgs));

	if ((iTargetCount = ProcessTargetString(sArgs, client, iTargets, MAXPLAYERS, COMMAND_FILTER_ALIVE | COMMAND_FILTER_NO_IMMUNITY, sTargetName, sizeof(sTargetName), bIsML)) <= 0)
	{
		ReplyToTargetError(client, iTargetCount);
		return Plugin_Handled;
	}

	float vecAimPoint[3];

	if (!TracePlayerAngles(client, vecAimPoint))
	{
		CPrintToChat(client, "{green}[SM] {default}%t", "Aimpoint Trace Failed");
		return Plugin_Handled;
	}

	for (int i = 0; i < iTargetCount; i++)
	{
		TeleportEntity(iTargets[i], vecAimPoint, NULL_VECTOR, NULL_VECTOR);
	}

	if (bIsML)
		CShowActivity2(client, "{green}[SM] {olive}", "%t", "Teleported Target To Aimpoint", sTargetName);
	else
		CShowActivity2(client, "{green}[SM] {olive}", "%t", "Teleported Target To Aimpoint", "_s", sTargetName);

	if (iTargetCount > 1)
		LogAction(client, -1, "\"%L\" teleported \"%s\" to their aimpoint", client, sTargetName);
	else
		LogAction(client, iTargets[0], "\"%L\" teleported \"%L\" to their aimpoint", client, iTargets[0]);

	return Plugin_Handled;
}

bool TracePlayerAngles(int client, float vecResult[3])
{
	if (!IsClientInGame(client))
		return false;

	float vecEyeAngles[3];
	float vecEyeOrigin[3];

	GetClientEyeAngles(client, vecEyeAngles);
	GetClientEyePosition(client, vecEyeOrigin);

	Handle hTraceRay = TR_TraceRayFilterEx(vecEyeOrigin, vecEyeAngles, MASK_SHOT_HULL, RayType_Infinite, TraceEntityFilter_FilterPlayers);

	if (TR_DidHit(hTraceRay))
	{
		TR_GetEndPosition(vecResult, hTraceRay);

		delete hTraceRay;

		return true;
	}

	delete hTraceRay;

	return false;
}

stock bool TraceEntityFilter_FilterPlayers(int entity, int contentsMask)
{
	return entity > MaxClients;
}
