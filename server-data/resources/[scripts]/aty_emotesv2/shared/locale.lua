Locale = 'en'

Locales = {
	["en"] = {
		["GAME"] = {
			["emote-not-found"] = "Emote not found!",
			["emote-request-sent"] = "You have sent an emote request to closest player.",
			["emote-request-failed"] = "There is no one close to you.",
			["emote-preview-play-failed"] = "You can't preview emotes that are too high or too low.",
			["emote-preview-failed-in-vehicle"] = "You can't preview emotes while in a vehicle.",
			["emote-request-received"] = "You have received an emote request."
		},

		["UI"] = {
			['menu_title'] = 'ATIYSU SCRIPTS',
			['menu_subtitle'] = 'EMOTES MENU',
			['settings_subtitle'] = 'MENU SETTINGS',
			['categories'] = 'Categories',
			['categories_desc'] = 'Select a category',
			['emotes'] = 'Emotes',
			['emotes_desc'] = 'Select an emote to play',
			['saved'] = 'Saved Emotes',
			['saved_desc'] = 'Your saved emotes',
			['Dances'] = 'Dances',
			['Emotes'] = 'Emotes',
			['Expressions'] = 'Expressions',
			['Favorites'] = 'Favorites',
			['PropEmotes'] = 'Prop Emotes',
			['Shared'] = 'Shared',
			['Walks'] = 'Walks',
			['All'] = 'All',
			['settings_theme'] = 'Menu Theme',
			['settings_options'] = 'Options',
			['setting_sequences'] = 'Sequences',
			['emote_name'] = 'Emote Name',
			['command'] = 'Command',
			['search_emotes'] = 'Search emotes...',
			['sequence_name'] = 'Sequence Name',
			['request_received'] = "You've got an emote request",
			['accept'] = 'Accept',
			['decline'] = 'Decline',
			['theme'] = 'Theme',
			['minified'] = 'Minified',
			['extended'] = 'Extended',
			['using'] = 'Using',
			['close_on_use'] = 'Close On Use',
			['request'] = 'Request',
			['enable_request'] = 'Enable Request',
		}
	}
}

function _L(key)
	if Locales[Locale] == nil then
		return "Locale not found"
	end

	if Locales[Locale]["GAME"][key] == nil then
		return "Key not found"
	end

	return Locales[Locale]["GAME"][key]
end
