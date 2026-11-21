Config = {
	Locale = "en",

	Commands = {
		Emote = "e",
		EmoteAlt = "emote",
		CancelAlt = "c",
		Cancel = "cancelemote",
		AcceptShared = "acceptemote",
		CancelShared = "cancelrequest",
		Crouch = "togglecrouch",
		Point = "point",
		Ragdoll = "ragdoll"
	},

	--https://docs.fivem.net/docs/game-references/input-mapper-parameter-ids/keyboard/
	CrouchKey = "LCONTROL",
	RagdollKey = "L",
	PointKey = "B",
	MenuKey = "F11",
	CancelKey = "X",
	AcceptSharedKey = "Y",
	CancelSharedKey = "N",  -- New key binding to cancel shared emote requests
	CancelHandsUp = true,
	HandsUpEmote = "handsup", -- Emote to play when cancelling with no active emote

	-- SHIFT KEY
	ShortcutKey = 21,

	EnablePreview = true, -- Enable the hologram emote preview system
	DefaultRequestEnabled = true, -- Default state for accepting shared emotes
	SharedEmoteTimeout = 5000, -- Maximum time (ms) to wait for a shared emote request
	SequenceEmoteWaitTime = 3000, -- Wait time (ms) between sequence emotes

	CrouchWalkStyle = "move_ped_crouched",
	CrouchStrafeStyle = "move_ped_crouched_strafing",

	MaxDistanceForSharedEmote = 5.0,
	MaxDistancesForPreview = { -- The maximum distances for the preview ped.
		[0] = 5.0,          -- CAMERA VIEW - THIRD PERSON NEAR
		[1] = 7.5,          -- CAMERA VIEW - THIRD PERSON MEDIUM
		[2] = 10.0,         -- CAMERA VIEW - THIRD PERSON FAR
		[3] = 0.0,          -- CAMERA VIEW - CINEMATIC
		[4] = 4.0           -- CAMERA VIEW - FIRST PERSON
	},

	Notify = function(message, notifyType)
		exports.aty_lib:getShared().Notify(message, notifyType)
	end
}
