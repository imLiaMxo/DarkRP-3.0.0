(function (root) {
	"use strict";

	var KEYWORDS = /^(and|break|do|else|elseif|end|false|for|function|if|in|local|nil|not|or|repeat|return|then|true|until|while|continue)$/;
	var OPERATORS = ["...", "..", "==", "~=", "!=", "<=", ">=", "&&", "||", "::"];

	var WEAPON_ALIASES = {
		keys: "darkrp_keys",
		arrest_stick: "darkrp_arrest_baton",
		unarrest_stick: "darkrp_unarrest_baton",
		door_ram: "darkrp_battering_ram",
		lockpick: "darkrp_lockpick",
		stunstick: "weapon_stunstick"
	};

	var DROPPED_WEAPONS = { pocket: true, weaponchecker: true, med_kit: true, weapon_keypadchecker: true };

	var DEFAULT_TEAMS = {
		TEAM_CITIZEN: "citizen",
		TEAM_POLICE: "police",
		TEAM_GANG: "gangster",
		TEAM_MOB: "mobboss",
		TEAM_GUN: "gundealer",
		TEAM_MEDIC: "medic",
		TEAM_CHIEF: "chief",
		TEAM_MAYOR: "mayor",
		TEAM_HOBO: "hobo"
	};

	var BUILTIN_CATEGORIES = {
		"citizens": "citizens",
		"civil protection": "government",
		"gangsters": "criminals"
	};

	var CONFIG_KEYS = {
		startingmoney: "economy.startingMoney",
		paydelay: "jobs.paydayInterval",
		changejobtime: "jobs.changeCooldown",
		DefaultWeapons: "jobs.defaultWeapons",
		maxdoors: "property.maxDoors",
		jailtimer: "police.arrestTime",
		wantedtime: "police.wantedTime",
		searchtime: "police.warrantTime",
		lockdowndelay: "police.lockdownCooldown",
		talkDistance: "chat.range.talk",
		whisperDistance: "chat.range.whisper",
		yellDistance: "chat.range.yell",
		ooc: "chat.ooc.enabled",
		voiceDistance: "voice.range.talk",
		voiceradius: "voice.proximity",
		allowrpnames: "players.customNames",
		currency: "currency.symbol",
		currencyThousandSeparator: "currency.thousands",
		maxlaws: "police.maxLaws",
		demotetime: "jobs.demoteBanTime",
		walkspeed: "rules.walkSpeed",
		runspeed: "rules.runSpeed",
		arrestspeed: "rules.arrestedSpeed",
		respawntime: "rules.respawnTime",
		babygodtime: "rules.spawnProtection",
		dropweapondeath: "rules.dropOnDeath",
		allowsprays: "rules.sprays",
		realisticfalldamage: "rules.realisticFallDamage",
		lottery: "lottery.enabled",
		minlotterycost: "lottery.minCost",
		maxlotterycost: "lottery.maxCost"
	};

	var CREATORS = {
		"DarkRP.createJob": "job",
		"AddExtraTeam": "job",
		"DarkRP.createShipment": "shipment",
		"AddCustomShipment": "shipment",
		"DarkRP.createEntity": "entity",
		"AddEntity": "entity",
		"DarkRP.createAmmoType": "ammo",
		"DarkRP.createVehicle": "vehicle",
		"AddCustomVehicle": "vehicle",
		"DarkRP.createCategory": "category",
		"AddDoorGroup": "doorGroup",
		"DarkRP.createEntityGroup": "doorGroup",
		"DarkRP.createGroupChat": "groupChat",
		"DarkRP.createAgenda": "agenda",
		"AddAgenda": "agenda"
	};

	var UNSUPPORTED = {
		"DarkRP.createFood": "The hunger mod is not part of DarkRP 3.",
		"DarkRP.createDemoteGroup": "Demote groups are not used in DarkRP 3.",
		"DarkRP.removeJob": "Remove a built-in job with DarkRP.Defaults:Disable(\"jobs\", id) in darkrp_config/modules.lua.",
		"DarkRP.removeShipment": "Remove a built-in entry with DarkRP.Defaults:Disable in darkrp_config/modules.lua.",
		"DarkRP.removeEntity": "Remove a built-in entry with DarkRP.Defaults:Disable in darkrp_config/modules.lua.",
		"DarkRP.removeAmmoType": "Remove a built-in entry with DarkRP.Defaults:Disable in darkrp_config/modules.lua."
	};

	var JOB_FIELDS = {
		color: 1, model: 1, description: 1, weapons: 1, command: 1, max: 1, salary: 1, admin: 1, vote: 1, hasLicense: 1,
		candemote: 1, category: 1, sortOrder: 1, mayor: 1, chief: 1, medic: 1, cook: 1, hobo: 1, ammo: 1, customCheck: 1,
		NeedToChangeFrom: 1, RequiresVote: 1, PlayerLoadout: 1, PlayerSpawn: 1
	};

	var JOB_HOOK_FIELDS = {
		PlayerDeath: 1, PlayerSelectSpawn: 1, PlayerCanPickupWeapon: 1, CanPlayerSuicide: 1, PlayerSetModel: 1,
		ShowSpare1: 1, ShowSpare2: 1, OnPlayerChangedTeam: 1, PlayerDeathSound: 1
	};

	var ENTRY_FIELDS = {
		shipment: { model: 1, entity: 1, price: 1, amount: 1, separate: 1, pricesep: 1, noship: 1, allowed: 1, category: 1, sortOrder: 1, customCheck: 1 },
		entity: { ent: 1, model: 1, price: 1, max: 1, cmd: 1, allowed: 1, category: 1, sortOrder: 1, customCheck: 1 },
		ammo: { name: 1, model: 1, price: 1, amountGiven: 1, allowed: 1, category: 1, sortOrder: 1, customCheck: 1 },
		vehicle: { name: 1, model: 1, price: 1, allowed: 1, label: 1, category: 1, sortOrder: 1, customCheck: 1 }
	};

	var LEGACY_CALLS = [
		[/:isCP\s*\(/, "ply:isCP()", "DarkRP.Jobs:HasFlag(ply, \"police\")"],
		[/:isMayor\s*\(/, "ply:isMayor()", "DarkRP.Jobs:HasFlag(ply, \"mayor\")"],
		[/:isChief\s*\(/, "ply:isChief()", "DarkRP.Jobs:HasFlag(ply, \"chief\")"],
		[/:getDarkRPVar\s*\(/, "ply:getDarkRPVar(name)", "DarkRP.Vars:Get(ply, name), or DarkRP.Economy:GetMoney(ply) for money"],
		[/:canAfford\s*\(/, "ply:canAfford(amount)", "DarkRP.Economy:CanAfford(ply, amount)"],
		[/:addMoney\s*\(/, "ply:addMoney(amount)", "DarkRP.Economy:AddMoney(ply, amount, {reason = \"...\"})"],
		[/:isArrested\s*\(/, "ply:isArrested()", "DarkRP.Police:IsArrested(ply)"],
		[/:isWanted\s*\(/, "ply:isWanted()", "DarkRP.Police:IsWanted(ply)"],
		[/:getJobTable\s*\(/, "ply:getJobTable()", "DarkRP.Jobs:Of(ply)"],
		[/DarkRP\.notify\s*\(/, "DarkRP.notify", "DarkRP.Notify:Send(ply, {type = \"info\", text = \"...\"})"]
	];

	var BUILTIN_JOBS = { citizen: 1, hobo: 1, police: 1, chief: 1, mayor: 1, gundealer: 1, medic: 1, gangster: 1, mobboss: 1 };
	var BUILTIN_POLICE = { police: 1, chief: 1 };
	var BUILTIN_HITMEN = { mobboss: 1 };
	var HITMAN_CALL = "DarkRP.addHitmanTeam";

	var BUILTIN_ENTRIES = {
		money_printer: 1, shipment_pistol: 1, shipment_smg: 1, shipment_shotgun: 1, shipment_revolver: 1, ammo_pistol: 1,
		ammo_smg: 1, ammo_buckshot: 1, ammo_357: 1, health_kit: 1, food: 1, armor: 1, lockpick: 1
	};

	var FILES = {
		jobs: "darkrp_customthings/jobs.lua",
		shop: "darkrp_customthings/shop.lua",
		doors: "darkrp_customthings/doors.lua",
		chat: "darkrp_customthings/chat.lua",
		settings: "darkrp_config/settings.lua"
	};

	var FILE_ORDER = ["jobs", "shop", "doors", "chat", "settings"];

	function tokenize(source) {
		var tokens = [];
		var comments = [];
		var index = 0;
		var line = 1;
		var length = source.length;

		function longBracket(at) {
			var match = /^\[(=*)\[/.exec(source.slice(at, at + 64));

			if (!match) {
				return null;
			}

			var close = "]" + match[1] + "]";
			var end = source.indexOf(close, at + match[0].length);

			end = end === -1 ? length : end + close.length;

			return { end: end, text: source.slice(at + match[0].length, end - close.length) };
		}

		function countLines(text) {
			return text.split("\n").length - 1;
		}

		while (index < length) {
			var char = source.charAt(index);
			var next = source.charAt(index + 1);

			if (char === "\n") {
				line += 1;
				index += 1;
			} else if (/\s/.test(char)) {
				index += 1;
			} else if ((char === "-" && next === "-") || (char === "/" && next === "/")) {
				var long = char === "-" ? longBracket(index + 2) : null;
				var end = long ? long.end : source.indexOf("\n", index);

				end = end === -1 ? length : end;
				comments.push([index, end]);
				line += countLines(source.slice(index, end));
				index = end;
			} else if (char === "/" && next === "*") {
				var close = source.indexOf("*/", index + 2);

				close = close === -1 ? length : close + 2;
				comments.push([index, close]);
				line += countLines(source.slice(index, close));
				index = close;
			} else if (char === "\"" || char === "'") {
				var cursor = index + 1;
				var text = "";

				while (cursor < length && source.charAt(cursor) !== char && source.charAt(cursor) !== "\n") {
					if (source.charAt(cursor) === "\\") {
						text += source.charAt(cursor + 1);
						cursor += 2;
					} else {
						text += source.charAt(cursor);
						cursor += 1;
					}
				}

				tokens.push({ type: "string", text: text, start: index, end: cursor + 1, line: line });
				index = cursor + 1;
			} else if (char === "[" && longBracket(index)) {
				var bracket = longBracket(index);

				tokens.push({ type: "string", text: bracket.text.replace(/^\r?\n/, ""), start: index, end: bracket.end, line: line });
				line += countLines(source.slice(index, bracket.end));
				index = bracket.end;
			} else if (/[0-9]/.test(char) || (char === "." && /[0-9]/.test(next))) {
				var number = /^(0[xX][0-9a-fA-F]+|[0-9]*\.?[0-9]+(?:[eE][+-]?[0-9]+)?)/.exec(source.slice(index, index + 48));

				tokens.push({ type: "number", text: number[0], start: index, end: index + number[0].length, line: line });
				index += number[0].length;
			} else if (/[A-Za-z_]/.test(char)) {
				var name = /^[A-Za-z_][A-Za-z0-9_]*/.exec(source.slice(index, index + 128))[0];

				tokens.push({ type: KEYWORDS.test(name) ? "keyword" : "name", text: name, start: index, end: index + name.length, line: line });
				index += name.length;
			} else {
				var operator = char;

				for (var i = 0; i < OPERATORS.length; i += 1) {
					if (source.substr(index, OPERATORS[i].length) === OPERATORS[i]) {
						operator = OPERATORS[i];
						break;
					}
				}

				tokens.push({ type: "symbol", text: operator, start: index, end: index + operator.length, line: line });
				index += operator.length;
			}
		}

		return { tokens: tokens, comments: comments };
	}

	function slug(text) {
		return String(text).toLowerCase().replace(/[^a-z0-9]+/g, "_").replace(/^_+|_+$/g, "");
	}

	function quote(text) {
		return "\"" + String(text).replace(/\\/g, "\\\\").replace(/"/g, "\\\"").replace(/\n/g, "\\n") + "\"";
	}

	function Converter(source) {
		var scanned = tokenize(source);

		this.source = source;
		this.tokens = scanned.tokens;
		this.comments = scanned.comments;
		this.notes = [];
		this.seenNotes = {};
		this.items = [];
		this.pending = [];
		this.teams = {};
		this.jobs = [];
		this.jobsById = {};
		this.categories = {};
		this.usedIds = {};
		this.settings = [];
		this.prices = [];
		this.police = [];
		this.hitmen = [];
		this.groupChats = 0;
		this.needsPermission = {};

		for (var team in DEFAULT_TEAMS) {
			this.teams[team] = DEFAULT_TEAMS[team];
		}
	}

	Converter.prototype.note = function (level, line, text) {
		var key = level + "|" + text;

		if (this.seenNotes[key]) {
			return;
		}

		this.seenNotes[key] = true;
		this.notes.push({ level: level, line: line, text: text });
	};

	Converter.prototype.slice = function (start, end) {
		var text = "";
		var cursor = start;

		this.comments.forEach(function (comment) {
			if (comment[1] <= cursor || comment[0] >= end) {
				return;
			}

			text += this.source.slice(cursor, Math.max(comment[0], cursor));
			cursor = Math.min(comment[1], end);
		}, this);

		return text + this.source.slice(cursor, end);
	};

	Converter.prototype.indentOf = function (offset) {
		var lineStart = this.source.lastIndexOf("\n", offset - 1) + 1;

		return /^[ \t]*/.exec(this.source.slice(lineStart, offset))[0];
	};

	Converter.prototype.protectedLines = function (expression, raw) {
		var locked = {};
		var cursor = 0;

		for (var i = expression.start; i < expression.end; i += 1) {
			var token = this.tokens[i];
			var literal = token.type === "string" ? this.source.slice(token.start, token.end) : "";
			var position = literal.indexOf("\n") === -1 ? -1 : raw.indexOf(literal, cursor);

			if (position !== -1) {
				var first = raw.slice(0, position).split("\n").length - 1;
				var count = literal.split("\n").length - 1;

				for (var line = first + 1; line <= first + count; line += 1) {
					locked[line] = true;
				}

				cursor = position + literal.length;
			}
		}

		return locked;
	};

	Converter.prototype.text = function (expression, level) {
		var first = this.tokens[expression.start];
		var last = this.tokens[expression.end - 1];
		var raw = this.slice(first.start, last.end);
		var locked = this.protectedLines(expression, raw);
		var lines = raw.split("\n");
		var base = this.indentOf(first.start).replace(/\t/g, "    ").length;
		var unit = /\n\t/.test(raw) ? 4 : 0;
		var output = [];

		if (lines.length === 1) {
			return raw.trim();
		}

		lines.forEach(function (line, index) {
			var spaces = /^ */.exec(line.replace(/\t/g, "    "))[0].length - base;

			if (index > 0 && !locked[index] && line.trim() !== "" && spaces > 0 && (unit === 0 || spaces < unit)) {
				unit = spaces;
			}
		});

		unit = unit || 4;

		lines.forEach(function (line, index) {
			if (locked[index]) {
				output.push(line);

				return;
			}

			var expanded = line.replace(/\t/g, "    ").replace(/\s+$/, "");
			var blank = expanded.trim() === "";
			var previous = output.length ? output[output.length - 1] : "";

			if (index === 0) {
				output.push(expanded.trim());
			} else if (!blank) {
				var spaces = Math.max(/^ */.exec(expanded)[0].length - base, 0);

				output.push(new Array(level + Math.round(spaces / unit) + 1).join("\t") + expanded.trim());
			} else if (previous.trim() !== "" && index < lines.length - 1) {
				output.push("");
			}
		});

		return output.join("\n");
	};

	Converter.prototype.matching = function (index) {
		var open = this.tokens[index].text;
		var close = { "(": ")", "{": "}", "[": "]" }[open];
		var depth = 0;

		for (var i = index; i < this.tokens.length; i += 1) {
			var token = this.tokens[i];

			if (token.type === "symbol" && token.text === open) {
				depth += 1;
			} else if (token.type === "symbol" && token.text === close) {
				depth -= 1;

				if (depth === 0) {
					return i;
				}
			}
		}

		return this.tokens.length - 1;
	};

	Converter.prototype.split = function (start, end) {
		var parts = [];
		var brackets = 0;
		var blocks = 0;
		var from = start;

		for (var i = start; i < end; i += 1) {
			var token = this.tokens[i];

			if (token.type === "symbol" && /^[({[]$/.test(token.text)) {
				brackets += 1;
			} else if (token.type === "symbol" && /^[)}\]]$/.test(token.text)) {
				brackets -= 1;
			} else if (token.type === "keyword" && /^(function|if|do|repeat)$/.test(token.text)) {
				blocks += 1;
			} else if (token.type === "keyword" && /^(end|until)$/.test(token.text)) {
				blocks -= 1;
			} else if (token.type === "symbol" && (token.text === "," || token.text === ";") && brackets === 0 && blocks === 0) {
				if (i > from) {
					parts.push({ start: from, end: i });
				}

				from = i + 1;
			}
		}

		if (end > from) {
			parts.push({ start: from, end: end });
		}

		return parts;
	};

	Converter.prototype.single = function (expression, type) {
		var token = this.tokens[expression.start];

		return expression.end - expression.start === 1 && token.type === type ? token : null;
	};

	Converter.prototype.stringOf = function (expression) {
		var token = expression && this.single(expression, "string");

		return token ? token.text : null;
	};

	Converter.prototype.numberOf = function (expression) {
		var token = expression && this.single(expression, "number");

		return token ? Number(token.text) : null;
	};

	Converter.prototype.boolOf = function (expression) {
		var token = expression && this.single(expression, "keyword");

		if (!token || !/^(true|false)$/.test(token.text)) {
			return null;
		}

		return token.text === "true";
	};

	Converter.prototype.isTable = function (expression) {
		var first = this.tokens[expression.start];

		return first.type === "symbol" && first.text === "{" && this.matching(expression.start) === expression.end - 1;
	};

	Converter.prototype.isFunction = function (expression) {
		var first = this.tokens[expression.start];

		return first.type === "keyword" && first.text === "function";
	};

	Converter.prototype.fields = function (expression) {
		var result = { named: {}, order: [], positional: [], keyed: [] };

		if (!expression || !this.isTable(expression)) {
			return result;
		}

		this.split(expression.start + 1, expression.end - 1).forEach(function (part) {
			var first = this.tokens[part.start];
			var second = this.tokens[part.start + 1];

			if (first.type === "name" && second && second.text === "=" && part.end > part.start + 2) {
				result.named[first.text] = { start: part.start + 2, end: part.end };
				result.order.push(first.text);
			} else if (first.text === "[" && first.type === "symbol") {
				var close = this.matching(part.start);
				var key = { start: part.start + 1, end: close };
				var value = { start: close + 2, end: part.end };
				var name = this.stringOf(key);

				if (name !== null) {
					result.named[name] = value;
					result.order.push(name);
				} else {
					result.keyed.push({ key: key, value: value });
				}
			} else {
				result.positional.push(part);
			}
		}, this);

		return result;
	};

	Converter.prototype.teamId = function (expression, line) {
		var token = this.single(expression, "name");

		if (!token) {
			return null;
		}

		if (this.teams[token.text]) {
			return this.teams[token.text];
		}

		var guess = slug(token.text.replace(/^TEAM_/, ""));

		this.note("check", line, token.text + " is not defined in what you pasted. Guessed the job id \"" + guess + "\"; paste the jobs file too, or correct it.");

		return guess;
	};

	Converter.prototype.teamList = function (expression, line) {
		var parts = this.isTable(expression) ? this.fields(expression).positional : [expression];
		var ids = [];

		parts.forEach(function (part) {
			var id = this.teamId(part, line);

			if (id === null) {
				this.note("check", line, "Could not read a job from `" + this.text(part, 0) + "`. Add its id by hand.");
			} else if (ids.indexOf(id) === -1) {
				ids.push(id);
			}
		}, this);

		return ids;
	};

	Converter.prototype.modernize = function (code, line) {
		var self = this;

		code = code.replace(/([A-Za-z_][A-Za-z0-9_]*)\s*:\s*Team\s*\(\s*\)\s*(==|~=|!=)\s*(TEAM_[A-Za-z0-9_]+)/g, function (match, subject, operator, team) {
			var id = self.teams[team];

			if (!id) {
				return match;
			}

			return "DarkRP.Jobs:Of(" + subject + ").id " + (operator === "!=" ? "~=" : operator) + " " + quote(id);
		});

		LEGACY_CALLS.forEach(function (entry) {
			if (entry[0].test(code)) {
				self.note("check", line, "`" + entry[1] + "` only exists while the legacy module is enabled. Use `" + entry[2] + "`.");
			}
		});

		var team = /\bTEAM_[A-Za-z0-9_]+\b/.exec(code);

		if (team) {
			self.note("check", line, "`" + team[0] + "` is still used inside a function. TEAM_ globals only exist while the legacy module is enabled; compare `DarkRP.Jobs:Of(ply).id` with the job id instead.");
		}

		return code;
	};

	Converter.prototype.code = function (expression, level, line) {
		var text = this.text(expression, level);

		return this.isFunction(expression) || /\bfunction\b/.test(text) ? this.modernize(text, line) : text;
	};

	Converter.prototype.uniqueId = function (id, line) {
		var candidate = id || "entry";
		var count = 1;

		while (this.usedIds[candidate]) {
			count += 1;
			candidate = id + "_" + count;
		}

		this.usedIds[candidate] = true;

		if (BUILTIN_ENTRIES[candidate]) {
			this.note("check", line, "The shop entry `" + candidate + "` has the same id as a built-in one and replaces it. Rename it to keep both.");
		}

		return candidate;
	};

	Converter.prototype.reportUnknown = function (fields, known, hooks, line, subject) {
		fields.order.forEach(function (name) {
			if (known[name]) {
				return;
			}

			if (name === "CustomCheckFailMsg") {
				this.note("dropped", line, subject + ": `CustomCheckFailMsg` was dropped. A refused customCheck now shows a standard message.");
			} else if (hooks && hooks[name]) {
				this.note("dropped", line, subject + ": the `" + name + "` job hook was dropped. Add a normal hook and check `DarkRP.Jobs:Of(ply).id`.");
			} else {
				this.note("dropped", line, subject + ": `" + name + "` has no equivalent and was dropped.");
			}
		}, this);
	};

	Converter.prototype.weapons = function (expression, line, subject) {
		if (!this.isTable(expression)) {
			this.note("check", line, subject + ": the weapon list is not a plain table, so old weapon names inside it were not translated.");

			return this.text(expression, 1);
		}

		var classes = [];

		this.fields(expression).positional.forEach(function (part) {
			var name = this.stringOf(part);

			if (name === null) {
				classes.push(this.text(part, 1));
			} else if (DROPPED_WEAPONS[name]) {
				this.note("dropped", line, subject + ": `" + name + "` no longer exists and was removed from the loadout.");
			} else {
				if (WEAPON_ALIASES[name]) {
					this.note("changed", line, "`" + name + "` was renamed to `" + WEAPON_ALIASES[name] + "`.");
				}

				classes.push(quote(WEAPON_ALIASES[name] || name));
			}
		}, this);

		return "{" + classes.join(", ") + "}";
	};

	Converter.prototype.jobCategory = function (expression, line) {
		var name = this.stringOf(expression);

		if (name === null) {
			return this.text(expression, 1);
		}

		var builtin = BUILTIN_CATEGORIES[name.toLowerCase()];

		if (builtin) {
			if (builtin !== slug(name)) {
				this.note("changed", line, "The category \"" + name + "\" became the built-in `" + builtin + "` category.");
			}

			return quote(builtin);
		}

		var id = slug(name);

		this.categories[id] = this.categories[id] || { name: quote(name), used: true };
		this.categories[id].used = true;

		return quote(id);
	};

	Converter.prototype.addJob = function (teamVariable, args, line) {
		var name = args[0];
		var fields = this.fields(args[1]);
		var named = fields.named;
		var label = this.stringOf(name);
		var command = named.command ? this.stringOf(named.command) : null;
		var id = slug(command || label || teamVariable || "job");
		var subject = label || id;
		var job = { id: id, line: line, lines: [], flags: {}, after: [] };

		if (!args[1] || !this.isTable(args[1])) {
			this.note("check", line, "The job \"" + subject + "\" is not written as a table, so it was kept as written.");

			return false;
		}

		if (teamVariable) {
			this.teams[teamVariable] = id;
		}

		if (BUILTIN_JOBS[id]) {
			this.note("check", line, "The job `" + id + "` has the same id as a built-in one and replaces it.");
		}

		job.name = this.text(name, 1);
		job.named = named;
		job.subject = subject;
		this.jobs.push(job);
		this.jobsById[id] = job;
		this.reportUnknown(fields, JOB_FIELDS, JOB_HOOK_FIELDS, line, subject);
		this.items.push({ file: "jobs", job: job });

		return true;
	};

	Converter.prototype.renderJob = function (job) {
		var named = job.named;
		var line = job.line;
		var lines = ["\tname = " + job.name + ","];
		var self = this;

		function raw(target, source) {
			if (named[source]) {
				lines.push("\t" + target + " = " + self.code(named[source], 1, line) + ",");
			}
		}

		raw("description", "description");
		raw("color", "color");

		if (named.model) {
			lines.push("\tmodels = " + (this.stringOf(named.model) === null ? this.text(named.model, 1) : "{" + this.text(named.model, 1) + "}") + ",");
		}

		if (named.weapons) {
			lines.push("\tweapons = " + this.weapons(named.weapons, line, job.subject) + ",");
		}

		raw("ammo", "ammo");
		raw("command", "command");

		if (named.max && this.numberOf(named.max) !== 0) {
			raw("max", "max");
		}

		raw("salary", "salary");

		if (named.category) {
			lines.push("\tcategory = " + this.jobCategory(named.category, line) + ",");
		}

		raw("sortOrder", "sortOrder");

		if ((named.vote && this.boolOf(named.vote) === true) || named.RequiresVote) {
			lines.push("\tvote = true,");

			if (named.RequiresVote) {
				this.note("changed", line, job.subject + ": `RequiresVote` became a plain `vote = true`. The function deciding when a vote is needed was dropped.");
			}
		}

		if (named.hasLicense && this.boolOf(named.hasLicense) === true) {
			lines.push("\tlicense = true,");
		}

		var admin = named.admin ? this.numberOf(named.admin) : 0;

		if (admin === 1 || admin === 2) {
			var node = admin === 1 ? "jobs.admin_only" : "jobs.superadmin_only";

			this.needsPermission[node] = admin === 1 ? "admin" : "superadmin";
			lines.push("\tpermission = " + quote(node) + ",");
			this.note("changed", line, job.subject + ": `admin = " + admin + "` became the permission node `" + node + "`, registered at the top of the file.");
		}

		if (named.NeedToChangeFrom) {
			var from = this.teamList(named.NeedToChangeFrom, line);

			if (from.length === 1) {
				lines.push("\tfrom = " + quote(from[0]) + ",");
			} else if (from.length > 1) {
				lines.push("\tfrom = {" + from.map(quote).join(", ") + "},");
			}
		}

		var flags = {};

		if (named.mayor && this.boolOf(named.mayor) === true) {
			flags.mayor = true;
			flags.government = true;
		}

		if (named.chief && this.boolOf(named.chief) === true) {
			flags.chief = true;
			flags.police = true;
			flags.government = true;
		}

		["medic", "hobo", "cook"].forEach(function (flag) {
			if (named[flag] && self.boolOf(named[flag]) === true) {
				flags[flag] = true;
			}
		});

		for (var flag in job.flags) {
			flags[flag] = true;
		}

		var flagNames = Object.keys(flags);

		if (flagNames.length) {
			lines.push("\tflags = {" + flagNames.map(function (flag) { return flag + " = true"; }).join(", ") + "},");
		}

		if (named.candemote && this.boolOf(named.candemote) === false) {
			lines.push("\tcanDemote = false,");
		}

		raw("customCheck", "customCheck");

		if (named.PlayerLoadout) {
			raw("loadout", "PlayerLoadout");
			this.note("changed", line, job.subject + ": `PlayerLoadout` became `loadout`. Returning true from it still skips the standard loadout.");
		}

		var output = "Jobs:Register(" + quote(job.id) + ", {\n" + lines.join("\n") + "\n})";

		if (named.PlayerSpawn) {
			var local = job.id.replace(/_([a-z0-9])/g, function (_, letter) { return letter.toUpperCase(); }) + "Spawn";

			output += "\n\nlocal " + local + " = " + this.code(named.PlayerSpawn, 0, line) +
				"\n\nhook.Add(\"PlayerSpawn\", " + quote("custom/" + job.id + "-spawn") + ", function(ply)\n" +
				"\tif DarkRP.Jobs:Of(ply).id ~= " + quote(job.id) + " then return end\n\n\t" + local + "(ply)\nend)";
			this.note("changed", line, job.subject + ": `PlayerSpawn` became a PlayerSpawn hook that checks the job.");
		}

		return output;
	};

	Converter.prototype.restrictions = function (named, line, lines) {
		if (named.allowed) {
			var ids = this.teamList(named.allowed, line);

			if (ids.length) {
				lines.push("\tjobs = {" + ids.map(quote).join(", ") + "},");
			}
		}

		if (named.customCheck) {
			lines.push("\tcustomCheck = " + this.code(named.customCheck, 1, line) + ",");
		}

		if (named.sortOrder) {
			lines.push("\tsortOrder = " + this.text(named.sortOrder, 1) + ",");
		}
	};

	Converter.prototype.entry = function (id, lines) {
		return "Market:Register(" + quote(id) + ", {\n" + lines.join("\n") + "\n})";
	};

	Converter.prototype.addShipment = function (args, line) {
		var self = this;
		var name = args[0];
		var fields = this.fields(args[1]);
		var named = fields.named;
		var label = this.stringOf(name) || "shipment";
		var base = slug(label);
		var noShip = named.noship && this.boolOf(named.noship) === true;
		var separate = named.separate && this.boolOf(named.separate) === true;

		this.reportUnknown(fields, ENTRY_FIELDS.shipment, null, line, label);

		if (named.model) {
			this.note("dropped", line, label + ": shipments all use the standard crate, so `model` was dropped.");
		}

		function common(kind, price, fallbackCategory) {
			var lines = ["\tkind = " + quote(kind) + ",", "\tname = " + self.text(name, 1) + ","];

			if (named.entity) {
				lines.push("\titem = " + self.text(named.entity, 1) + ",");
				lines.push("\tweapon = " + self.text(named.entity, 1) + ",");
			}

			if (kind === "shipment") {
				lines.push("\tamount = " + (named.amount ? self.text(named.amount, 1) : "1") + ",");
			}

			lines.push("\tprice = " + (price ? self.text(price, 1) : "0") + ",");
			lines.push("\tcategory = " + (named.category ? self.text(named.category, 1) : quote(fallbackCategory)) + ",");

			return lines;
		}

		this.items.push({
			file: "shop",
			render: function () {
				var blocks = [];

				if (!noShip) {
					var crate = common("shipment", named.price, "shipments");

					self.restrictions(named, line, crate);
					blocks.push(self.entry(self.uniqueId("shipment_" + base, line), crate));
				}

				if (separate || noShip) {
					var single = common("item", named.pricesep || named.price, "weapons");

					self.restrictions(named, line, single);
					blocks.push(self.entry(self.uniqueId(base, line), single));
				}

				return blocks.join("\n\n");
			}
		});

		return true;
	};

	Converter.prototype.addEntry = function (kind, args, line) {
		var self = this;
		var table = kind === "vehicle" ? args[0] : args[1];
		var fields = this.fields(table);
		var named = fields.named;
		var first = kind === "vehicle" ? named.name : args[0];
		var label = (first && this.stringOf(first)) || kind;
		var prefix = { entity: "", ammo: "ammo_", vehicle: "vehicle_" }[kind];
		var lines = ["\tkind = " + quote(kind) + ","];

		if (!table || !this.isTable(table) || !first) {
			this.note("check", line, "A " + kind + " definition could not be read, so it was kept as written.");

			return false;
		}

		this.reportUnknown(fields, ENTRY_FIELDS[kind], null, line, label);

		if (kind === "entity") {
			lines.push("\tname = " + this.text(first, 1) + ",");

			if (named.ent) {
				lines.push("\tentity = " + this.text(named.ent, 1) + ",");
			}
		} else if (kind === "ammo") {
			lines.push("\tname = " + (named.name ? this.text(named.name, 1) : this.text(first, 1)) + ",");
			lines.push("\tammoType = " + this.text(first, 1) + ",");
			lines.push("\tamount = " + (named.amountGiven ? this.text(named.amountGiven, 1) : "1") + ",");
		} else {
			lines.push("\tname = " + this.text(named.label || first, 1) + ",");
			lines.push("\tvehicle = " + this.text(first, 1) + ",");
		}

		if (named.model && kind !== "ammo") {
			lines.push("\tmodel = " + this.text(named.model, 1) + ",");
		}

		lines.push("\tprice = " + (named.price ? this.text(named.price, 1) : "0") + ",");

		if (named.max && kind === "entity") {
			lines.push("\tmax = " + this.text(named.max, 1) + ",");
		}

		if (named.cmd && kind === "entity") {
			lines.push("\tcommand = " + this.text(named.cmd, 1) + ",");
		}

		lines.push("\tcategory = " + (named.category ? this.text(named.category, 1) : quote({ entity: "general", ammo: "ammo", vehicle: "vehicles" }[kind])) + ",");

		this.items.push({
			file: "shop",
			render: function () {
				var all = lines.slice();

				self.restrictions(named, line, all);

				return self.entry(self.uniqueId(prefix + slug(label), line), all);
			}
		});

		return true;
	};

	Converter.prototype.addCategory = function (args, line) {
		var named = this.fields(args[0]).named;
		var name = named.name ? this.stringOf(named.name) : null;
		var kind = named.categorises ? this.stringOf(named.categorises) : null;

		if (kind !== "jobs" || name === null) {
			this.note("dropped", line, "The " + (kind || "unknown") + " category \"" + (name || "?") + "\" was dropped. Shop categories are plain text on each entry and need no registration.");

			return true;
		}

		if (BUILTIN_CATEGORIES[name.toLowerCase()]) {
			this.note("changed", line, "The category \"" + name + "\" is built in as `" + BUILTIN_CATEGORIES[name.toLowerCase()] + "` and was not registered again.");

			return true;
		}

		if (named.canSee || named.startExpanded) {
			this.note("dropped", line, "Category \"" + name + "\": `canSee` and `startExpanded` have no equivalent and were dropped.");
		}

		this.categories[slug(name)] = {
			name: this.text(named.name, 1),
			color: named.color ? this.text(named.color, 1) : null,
			sortOrder: named.sortOrder ? this.text(named.sortOrder, 1) : null,
			used: true
		};

		return true;
	};

	Converter.prototype.membership = function (ids, level) {
		var pad = new Array(level + 1).join("\t");

		if (ids.length === 1) {
			return "function(ply) return DarkRP.Jobs:Of(ply).id == " + quote(ids[0]) + " end";
		}

		return "function(ply)\n" + pad + "\tlocal id = DarkRP.Jobs:Of(ply).id\n\n" + pad + "\treturn " +
			ids.map(function (id) { return "id == " + quote(id); }).join(" or ") + "\n" + pad + "end";
	};

	Converter.prototype.addDoorGroup = function (args, line) {
		var self = this;
		var name = args[0];
		var label = name ? this.stringOf(name) : null;

		if (label === null) {
			this.note("check", line, "A door group without a plain name could not be converted.");

			return false;
		}

		this.items.push({
			file: "doors",
			render: function () {
				var ids = [];

				args.slice(1).forEach(function (part) {
					self.teamList(part, line).forEach(function (id) {
						if (ids.indexOf(id) === -1) {
							ids.push(id);
						}
					});
				});

				return "DarkRP.Property:RegisterGroup(" + quote(slug(label)) + ", {\n\tname = " + self.text(name, 1) +
					",\n\tisMember = " + self.membership(ids, 1) + ",\n})";
			}
		});

		this.note("changed", line, "Door group \"" + label + "\" now has the id `" + slug(label) + "`. Assign doors to it in game with /doorgroup " + slug(label) + ".");

		return true;
	};

	Converter.prototype.addGroupChat = function (args, line) {
		var self = this;

		this.groupChats += 1;

		var id = "group_" + this.groupChats;

		this.items.push({
			file: "chat",
			render: function () {
				var member = args.length === 1 && self.isFunction(args[0])
					? self.code(args[0], 1, line)
					: self.membership([].concat.apply([], args.map(function (part) { return self.teamList(part, line); })), 1);

				return "DarkRP.Chat:RegisterGroup(" + quote(id) + ", {\n\tname = \"Group\",\n\tisMember = " + member + ",\n})";
			}
		});

		this.note("check", line, "Group chats now have an id and a name. This one was called `" + id + "` and \"Group\"; rename both.");

		return true;
	};

	Converter.prototype.addAgenda = function (args, line) {
		var self = this;
		var title = args[0];
		var label = title ? this.stringOf(title) : null;

		if (label === null || args.length < 3) {
			this.note("check", line, "An agenda without a plain title, its managers and its listeners could not be converted.");

			return false;
		}

		this.items.push({
			file: "jobs",
			render: function () {
				var list = function (part) {
					return "{" + self.teamList(part, line).map(quote).join(", ") + "}";
				};

				return "DarkRP.Agendas:Register(" + quote(slug(label)) + ", {\n\ttitle = " + self.text(title, 1) +
					",\n\tmanagers = " + list(args[1]) + ",\n\tlisteners = " + list(args[2]) + ",\n})";
			}
		});

		this.note("changed", line, "Agenda \"" + label + "\" now has the id `" + slug(label) + "`.");

		return true;
	};

	Converter.prototype.addSetting = function (key, value, line) {
		var mapped = CONFIG_KEYS[key];
		var flag = this.boolOf(value);

		if (mapped) {
			var text = key === "DefaultWeapons" ? this.weapons(value, line, "GM.Config.DefaultWeapons") : this.text(value, 1);

			this.settings.push("\t[" + quote(mapped) + "] = " + text + ",");
		} else if (key === "currencyLeft") {
			this.settings.push("\t[\"currency.symbolAfter\"] = " + (flag === null ? "not (" + this.text(value, 1) + ")" : String(!flag)) + ",");
		} else if (key === "babygod") {
			if (flag === false) {
				this.settings.push("\t[\"rules.spawnProtection\"] = 0,");
			}
		} else if (key === "deathblack") {
			this.settings.push("\t[\"rules.deathView\"] = " + (flag === null ? "(" + this.text(value, 1) + ") and \"black\" or \"default\"" : (flag ? "\"black\"" : "\"default\"")) + ",");
		} else if (key === "dropmoneyondeath") {
			this.settings.push("\t[\"economy.deathDropPercent\"] = " + (flag === null ? "(" + this.text(value, 1) + ") and 100 or 0" : (flag ? "100" : "0")) + ",");
		} else if (key === "doorcost" || key === "vehiclecost") {
			this.prices.push("\t\t[" + quote(key === "doorcost" ? "property:door" : "property:vehicle") + "] = " + this.text(value, 2) + ",");
		} else {
			this.note("dropped", line, "`GM.Config." + key + "` has no equivalent setting and was dropped.");

			return true;
		}

		if (!this.settingsQueued) {
			this.settingsQueued = true;
			this.items.push({ file: "settings", settings: true });
		}

		return true;
	};

	Converter.prototype.callee = function (index) {
		var parts = [];
		var cursor = index;

		while (this.tokens[cursor] && this.tokens[cursor].type === "name") {
			parts.push(this.tokens[cursor].text);

			if (!this.tokens[cursor + 1] || this.tokens[cursor + 1].text !== ".") {
				return { name: parts.join("."), next: cursor + 1 };
			}

			cursor += 2;
		}

		return null;
	};

	Converter.prototype.callArgs = function (index) {
		var token = this.tokens[index];

		if (!token) {
			return null;
		}

		if (token.type === "symbol" && token.text === "(") {
			var close = this.matching(index);

			return { args: this.split(index + 1, close), next: close + 1 };
		}

		if (token.type === "symbol" && token.text === "{") {
			var end = this.matching(index);

			return { args: [{ start: index, end: end + 1 }], next: end + 1 };
		}

		return null;
	};

	Converter.prototype.expressionEnd = function (index) {
		var brackets = 0;
		var blocks = 0;

		for (var i = index; i < this.tokens.length; i += 1) {
			var token = this.tokens[i];
			var following = this.tokens[i + 1];

			if (token.type === "symbol" && /^[({[]$/.test(token.text)) {
				brackets += 1;
			} else if (token.type === "symbol" && /^[)}\]]$/.test(token.text)) {
				brackets -= 1;
			} else if (token.type === "keyword" && /^(function|if|do|repeat)$/.test(token.text)) {
				blocks += 1;
			} else if (token.type === "keyword" && /^(end|until)$/.test(token.text)) {
				blocks -= 1;
			}

			var open = brackets > 0 || blocks > 0;
			var continues = (token.type === "symbol" && !/^[)}\]]$/.test(token.text)) || (token.type === "keyword" && /^(and|or|not)$/.test(token.text));
			var joined = following && ((following.type === "symbol" && !/^[({[]$/.test(following.text) && following.text !== ";") ||
				(following.type === "keyword" && /^(and|or)$/.test(following.text)));
			var sameLine = following && following.line === token.line;

			if (!open && !continues && !(joined || sameLine)) {
				return i + 1;
			}

			if (!open && following && following.text === ";") {
				return i + 1;
			}
		}

		return this.tokens.length;
	};

	Converter.prototype.statement = function (index) {
		var start = index;
		var token = this.tokens[index];

		if (token.type === "keyword" && token.text === "local") {
			index += 1;
			token = this.tokens[index];
		}

		if (!token || token.type !== "name") {
			return null;
		}

		var target = this.callee(index);

		if (!target) {
			return null;
		}

		var after = this.tokens[target.next];
		var line = this.tokens[start].line;

		if (after && after.type === "symbol" && after.text === "=") {
			var value = this.callee(target.next + 1);
			var call = value && CREATORS[value.name] === "job" ? this.callArgs(value.next) : null;
			var config = /^(GM|GAMEMODE)\.Config\.([A-Za-z_][A-Za-z0-9_]*)$/.exec(target.name);
			var field = /^(GM|GAMEMODE)\.(DefaultTeam|CivilProtection)$/.exec(target.name);

			if (call) {
				return this.addJob(target.name, call.args, line) ? call.next : null;
			}

			if (!config && !field) {
				return null;
			}

			var end = this.expressionEnd(target.next + 1);
			var expression = { start: target.next + 1, end: end };

			if (config) {
				this.addSetting(config[2], expression, line);
			} else if (field[2] === "DefaultTeam") {
				this.defaultTeam = { expression: expression, line: line };
			} else {
				this.fields(expression).keyed.forEach(function (entry) {
					if (this.boolOf(entry.value) !== false) {
						this.police.push({ expression: entry.key, line: line });
					}
				}, this);
			}

			return end;
		}

		var kind = CREATORS[target.name];
		var hitman = target.name === HITMAN_CALL;
		var args = (kind || hitman || UNSUPPORTED[target.name]) ? this.callArgs(target.next) : null;

		if (!args) {
			return null;
		}

		if (hitman) {
			if (!args.args.length) {
				return null;
			}

			this.hitmen.push({ expression: args.args[0], line: line });

			return args.next;
		}

		if (UNSUPPORTED[target.name]) {
			this.note("dropped", line, "`" + target.name + "` was dropped. " + UNSUPPORTED[target.name]);

			return args.next;
		}

		var handled = kind === "job" ? this.addJob(null, args.args, line)
			: kind === "shipment" ? this.addShipment(args.args, line)
			: kind === "category" ? this.addCategory(args.args, line)
			: kind === "doorGroup" ? this.addDoorGroup(args.args, line)
			: kind === "groupChat" ? this.addGroupChat(args.args, line)
			: kind === "agenda" ? this.addAgenda(args.args, line)
			: this.addEntry(kind, args.args, line);

		return handled ? args.next : null;
	};

	Converter.prototype.passthrough = function (start, end, line) {
		var text = this.slice(start, end).replace(/[ \t]+$/gm, "").replace(/\n{3,}/g, "\n\n").replace(/^\s*;?\s*\n/, "").trim();

		if (text === "" || text === ";") {
			return;
		}

		this.pending.push({ code: this.modernize(text, line), line: line });
		this.note("check", line, "Code that is not a DarkRP definition was kept as written. Check it still makes sense where it ended up.");

		if (/createJob|createShipment|createEntity|AddExtraTeam/.test(text)) {
			this.note("check", line, "A definition inside a block or function was not converted. Only definitions at the top level of the file are.");
		}
	};

	Converter.prototype.flushPending = function () {
		var last = this.items[this.items.length - 1];
		var file = last ? last.file : "jobs";

		this.pending.forEach(function (chunk) {
			this.items.splice(this.items.length - 1, 0, { file: file, code: chunk.code });
		}, this);

		this.pending = [];
	};

	Converter.prototype.scan = function () {
		var brackets = 0;
		var blocks = 0;
		var index = 0;
		var lastEnd = 0;
		var lastLine = 1;

		while (index < this.tokens.length) {
			var token = this.tokens[index];
			var count = this.items.length;
			var next = brackets === 0 && blocks === 0 ? this.statement(index) : null;

			if (next) {
				this.recognised = true;
				this.passthrough(lastEnd, token.start, lastLine);

				if (this.items.length > count) {
					this.flushPending();
				}

				lastEnd = this.tokens[next - 1].end;
				lastLine = this.tokens[next] ? this.tokens[next].line : lastLine;
				index = next;
			} else {
				if (token.type === "symbol" && /^[({[]$/.test(token.text)) {
					brackets += 1;
				} else if (token.type === "symbol" && /^[)}\]]$/.test(token.text)) {
					brackets -= 1;
				} else if (token.type === "keyword" && /^(function|if|do|repeat)$/.test(token.text)) {
					blocks += 1;
				} else if (token.type === "keyword" && /^(end|until)$/.test(token.text)) {
					blocks -= 1;
				}

				index += 1;
			}
		}

		this.passthrough(lastEnd, this.source.length, lastLine);

		if (this.pending.length) {
			var file = this.items.length ? this.items[this.items.length - 1].file : "jobs";

			this.pending.forEach(function (chunk) {
				this.items.push({ file: file, code: chunk.code });
			}, this);
		}
	};

	Converter.prototype.finish = function () {
		var self = this;
		var blocks = {};
		var headers = { jobs: [], shop: [], doors: [], chat: [], settings: [] };
		var external = [];

		this.police.forEach(function (entry) {
			var id = self.teamId(entry.expression, entry.line);
			var job = id && self.jobsById[id];

			if (job) {
				job.flags.police = true;
				job.flags.government = true;
			} else if (id && !BUILTIN_POLICE[id] && external.indexOf(id) === -1) {
				external.push(id);
			}
		});

		if (this.police.length) {
			this.note("changed", this.police[0].line, "`GAMEMODE.CivilProtection` became `flags = {police = true, government = true}` on each listed job.");
		}

		if (external.length) {
			this.items.push({
				file: "jobs",
				code: "for _, id in ipairs({" + external.map(quote).join(", ") + "}) do\n\tlocal job = Jobs:Get(id)\n\n\tif job then\n" +
					"\t\tjob.flags.police = true\n\t\tjob.flags.government = true\n\tend\nend"
			});
			this.note("check", this.police[0].line, "`CivilProtection` lists " + external.map(function (id) { return "`" + id + "`"; }).join(", ") +
				", defined elsewhere. The loop at the end of jobs.lua gives them police powers, as DarkRP 2 did. Delete it if they should not arrest.");
		}

		var hired = [];

		this.hitmen.forEach(function (entry) {
			var id = self.teamId(entry.expression, entry.line);
			var job = id && self.jobsById[id];

			if (job) {
				job.flags.hitman = true;
			} else if (id && !BUILTIN_HITMEN[id] && hired.indexOf(id) === -1) {
				hired.push(id);
			}
		});

		if (this.hitmen.length) {
			this.note("changed", this.hitmen[0].line, "`DarkRP.addHitmanTeam` became `flags = {hitman = true}` on the job. Contracts are handled by the `hitman` module.");
		}

		if (hired.length) {
			this.items.push({
				file: "jobs",
				code: "for _, id in ipairs({" + hired.map(quote).join(", ") + "}) do\n\tlocal job = Jobs:Get(id)\n\n\tif job then\n" +
					"\t\tjob.flags.hitman = true\n\tend\nend"
			});
			this.note("check", this.hitmen[0].line, "`addHitmanTeam` names " + hired.map(function (id) { return "`" + id + "`"; }).join(", ") +
				", defined elsewhere. The loop at the end of jobs.lua lets them take contracts.");
		}

		if (this.defaultTeam) {
			var defaultId = this.teamId(this.defaultTeam.expression, this.defaultTeam.line);

			if (defaultId && defaultId !== "citizen") {
				this.settings.push("\t[\"jobs.default\"] = " + quote(defaultId) + ",");
				this.note("changed", this.defaultTeam.line, "`GAMEMODE.DefaultTeam` became the `jobs.default` setting.");

				if (!this.settingsQueued) {
					this.items.push({ file: "settings", settings: true });
				}
			}
		}

		this.items.forEach(function (item) {
			var text = item.job ? self.renderJob(item.job) : item.render ? item.render() : item.code;

			if (item.settings) {
				var lines = self.settings.slice();

				if (self.prices.length) {
					lines.push("\t[\"economy.prices\"] = {\n" + self.prices.join("\n") + "\n\t},");
				}

				text = "DarkRP.Config:SetMany({\n" + lines.join("\n") + "\n})";
			}

			if (text) {
				blocks[item.file] = blocks[item.file] || [];
				blocks[item.file].push(text);
			}
		});

		if (blocks.jobs || Object.keys(this.categories).length) {
			blocks.jobs = blocks.jobs || [];
			headers.jobs.push("local Jobs = DarkRP.Jobs");

			Object.keys(this.needsPermission).forEach(function (node) {
				headers.jobs.push("DarkRP.Permissions:RegisterNode(" + quote(node) + ", {\n\tdescription = \"Join jobs reserved for " +
					self.needsPermission[node] + "s.\",\n\tdefault = " + quote(self.needsPermission[node]) + ",\n})");
			});

			Object.keys(this.categories).forEach(function (id) {
				var category = self.categories[id];
				var lines = ["\tname = " + category.name + ","];

				if (category.color) {
					lines.push("\tcolor = " + category.color + ",");
				}

				if (category.sortOrder) {
					lines.push("\tsortOrder = " + category.sortOrder + ",");
				}

				headers.jobs.push("Jobs:RegisterCategory(" + quote(id) + ", {\n" + lines.join("\n") + "\n})");
			});
		}

		if (blocks.shop) {
			headers.shop.push("local Market = DarkRP.Market");
		}

		var files = [];

		FILE_ORDER.forEach(function (file) {
			if (blocks[file]) {
				files.push({ path: FILES[file], code: headers[file].concat(blocks[file]).join("\n\n") + "\n" });
			}
		});

		this.notes.sort(function (left, right) {
			return left.line - right.line;
		});

		return { files: files, notes: this.notes };
	};

	function convert(source) {
		var converter = new Converter(String(source || "").replace(/\r\n?/g, "\n"));

		converter.scan();

		if (!converter.recognised) {
			return {
				files: [],
				notes: converter.notes.filter(function (note) {
					return /inside a block/.test(note.text);
				})
			};
		}

		return converter.finish();
	}

	var api = { convert: convert, tokenize: tokenize };

	if (typeof module !== "undefined" && module.exports) {
		module.exports = api;
	} else {
		root.DarkRPConverter = api;
	}
})(typeof window !== "undefined" ? window : this);
