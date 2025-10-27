--!strict

export type LocaleStrings = {
	UI: { [string]: string },
	Hints: { [string]: string },
	Buttons: { [string]: string },
	QuickChat: { [string]: string },
	Warnings: { [string]: string },
}

export type LocalizationTable = {
	[string]: LocaleStrings,
}

local Localization: LocalizationTable = {
	["en-us"] = {
		UI = {
			BodyTemp = "Body Temperature",
			Noise = "Noise",
			Mission = "Mission",
			StormWarning = "Whiteout! Return to the safe zone.",
			OutOfBounds = "Whiteout Boundary",
			Heat = "Heat",
			Pause = "Pause",
		},
		Hints = {
			PressToPing = "Hold {ActionPing} to ping location.",
			LowTemp = "Temperature critical, seek warmth!",
			StormGrace = "You have %.1fs before the storm causes damage.",
			DirectorHunt = "The director escalated to HUNT!",
			TutorialMove = "Move with {ActionMove} and stay near the flare.",
		},
		Buttons = {
			Play = "Deploy",
			Settings = "Settings",
			Store = "Store",
			Resume = "Resume",
			Leave = "Leave",
			Apply = "Apply",
		},
		QuickChat = {
			GoingToGenerator = "Heading to generator!",
			MonsterHere = "Monster here!",
			NeedCan = "Need fuel can!",
			ReturnZone = "Returning to zone!",
			TakeHeat = "Take heat pack!",
			CoverMe = "Cover me!",
		},
		Warnings = {
			Photosensitive = "Photosensitive warning: disable flashes in settings.",
			VoiceDisabled = "Voice chat unavailable. Quick Chat enabled.",
			Offline = "Offline mode: progress will not be saved.",
		},
	},
	["ru-ru"] = {
		UI = {
			BodyTemp = "Температура тела",
			Noise = "Шум",
			Mission = "Задачи",
			StormWarning = "Белая буря! Вернись в зону.",
			OutOfBounds = "Граница бури",
			Heat = "Тепло",
			Pause = "Пауза",
		},
		Hints = {
			PressToPing = "Удерживай {ActionPing}, чтобы поставить пинг.",
			LowTemp = "Критический холод! Найди тепло.",
			StormGrace = "Осталось %.1f с до урона бурей.",
			DirectorHunt = "Директор: фаза ОХОТА.",
			TutorialMove = "Двигайся {ActionMove} и держись возле фальшфайера.",
		},
		Buttons = {
			Play = "Вперёд",
			Settings = "Настройки",
			Store = "Магазин",
			Resume = "Продолжить",
			Leave = "Выйти",
			Apply = "Применить",
		},
		QuickChat = {
			GoingToGenerator = "Иду к генератору!",
			MonsterHere = "Монстр здесь!",
			NeedCan = "Нужна канистра!",
			ReturnZone = "Возвращаюсь в зону!",
			TakeHeat = "Возьми термопакет!",
			CoverMe = "Прикрой меня!",
		},
		Warnings = {
			Photosensitive = "Предупреждение: вспышки можно отключить в настройках.",
			VoiceDisabled = "Голосовой чат недоступен. Используй быстрые фразы.",
			Offline = "Оффлайн-режим: прогресс не сохранится.",
		},
	},
	["es-es"] = {
		UI = {
			BodyTemp = "Temperatura corporal",
			Noise = "Ruido",
			Mission = "Objetivos",
			StormWarning = "Tormenta blanca, regresa a la zona segura.",
			OutOfBounds = "Límite de la tormenta",
			Heat = "Calor",
			Pause = "Pausa",
		},
		Hints = {},
		Buttons = {
			Play = "Desplegar",
			Settings = "Opciones",
			Store = "Tienda",
			Resume = "Continuar",
			Leave = "Salir",
			Apply = "Aplicar",
		},
		QuickChat = {},
		Warnings = {
			Photosensitive = "Advertencia: puedes desactivar destellos en ajustes.",
			VoiceDisabled = "Chat de voz no disponible. Usa chat rápido.",
			Offline = "Modo sin conexión: progreso no guardado.",
		},
	},
	["pt-br"] = {
		UI = {
			BodyTemp = "Temperatura",
			Noise = "Ruído",
			Mission = "Missão",
			StormWarning = "Nevasca! Volte para a zona segura.",
			OutOfBounds = "Limite da tempestade",
			Heat = "Calor",
			Pause = "Pausar",
		},
		Hints = {},
		Buttons = {
			Play = "Jogar",
			Settings = "Configurações",
			Store = "Loja",
			Resume = "Retomar",
			Leave = "Sair",
			Apply = "Aplicar",
		},
		QuickChat = {},
		Warnings = {
			Photosensitive = "Aviso: flashes podem ser desativados nas configurações.",
			VoiceDisabled = "Chat de voz indisponível. Use chat rápido.",
			Offline = "Modo offline: progresso não será salvo.",
		},
	},
}

return table.freeze(Localization)
