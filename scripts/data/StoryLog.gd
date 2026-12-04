extends RefCounted

class_name StoryLog

## The journal's LOGBOOK: dated, factual lines. The PRELUDE is what the Ark and
## the operators before this one recorded; every deployment then adds its own
## lines - one when the operator lands, one per campaign goal, and an Ark line
## when contact is lost. Dates are years since the war (Y) and the deployment's
## day, which moves on each time a drone comes home.

const FIRST_DEPLOYMENT_YEAR := 61

const PRELUDE := [
	{"date": "Y0", "author": "ARK", "text": "Orbital exchange over. Grids, satellites and networks down across the hemisphere. Station sealed with 212 aboard."},
	{"date": "Y3", "author": "ARK", "text": "Kill-satellites still active. They strike heat, smoke, noise and radio. Nothing visible survives on the surface."},
	{"date": "Y9", "author": "ARK", "text": "Cryo shelters confirmed below. Doctrine: one operator at a time, quiet tools only. Paper, springs, living cultures."},
	{"date": "Y22", "author": "OP. HALE", "text": "Shelter reached. Air clean. Route table made from a door and string. Butterfly flies."},
	{"date": "Y23", "author": "ARK", "text": "Contact with OP. HALE lost. Last line: a light on the tower to the north."},
	{"date": "Y31", "author": "OP. ORSA", "text": "Tank running on pond algae. First meal not from the Ark. Something walks round the shelter at night. Not an animal."},
	{"date": "Y31", "author": "ARK", "text": "OP. ORSA found dead in the field. Surveillance drone. Recorded: a drone that walks the same path twice leaves a pattern."},
	{"date": "Y44", "author": "OP. KASPAR", "text": "Machines patrol the north. A big one stands at the tower and never moves. Calling it the WARDEN. While it stands, the sky sees this valley."},
	{"date": "Y45", "author": "ARK", "text": "OP. KASPAR's journal brought back by drone. Recipes kept. Operator not recovered."},
	{"date": "Y58", "author": "OP. NIN", "text": "Spring came early: mud, birds. If the WARDEN falls, the valley goes dark to the satellites. Then people can come down. Not one. Many."},
	{"date": "Y58", "author": "ARK", "text": "OP. NIN lost in cryo transfer. Journal kept. Next deployment scheduled."},
]

## The operator's first line, by profile.
const DEPLOY_ENTRIES := {
	"lera": "Deployed. Cryo lid cold, shelter intact. Two drones in the cabinet, both wind. Starting with the butterfly.",
	"mira": "Deployed. Shelter dry, smells of old moss. Fresh tracks in the mud outside, dog-sized. Two drones in the cabinet.",
	"dren": "Deployed. One knife, two drones. Door stays shut until I know what is north.",
	"vega": "Deployed with a live growth medium sample from the Ark. Shelter cold. First task: find out what grows here.",
}
const DEPLOY_ENTRY_DEFAULT := "Deployed. Shelter intact. Two drones in the cabinet."

## Lines written when a campaign goal is done. author "" = the operator.
const GOAL_ENTRIES := {
	"step_outside": [{"author": "", "text": "Went out on foot. Cold, wet, quiet. My tracks lead straight back to the door."}],
	"drone_scan": [{"author": "", "text": "Butterfly back. A place charted without leaving a footprint."}],
	"find_facility": [{"author": "", "text": "Found the old facility. Tanks, pipes, cold metal. HALE's notes said it was here."}],
	"bring_home": [{"author": "", "text": "Spider back with salvage. Walked out and home on a tape I punched."}],
	"learn_recipe": [{"author": "", "text": "First recipe worked out from what the drones found. Written down."}],
	"growth_medium": [{"author": "", "text": "Growth medium made. Something can live here besides me."}],
	"tank": [{"author": "", "text": "Tank built. It is warm. Warm things are seen."}],
	"grow_food": [{"author": "", "text": "Rations out of the tank. Food that did not come from the Ark. The first week is over."}],
	"make_medicine": [{"author": "", "text": "Made medicine from what grows here. I can feed myself and mend myself. Now I can stay."}],
	"survive_visit": [{"author": "", "text": "Something came to the shelter and I won. Hands still shaking."}],
	"arm": [{"author": "", "text": "Made a weapon. It hangs by the door."}],
	"leaks": [{"author": "", "text": "Leak detector up. The needle moves when I work. Working in the dark now."}],
	"tame": [{"author": "", "text": "The animal from the cage eats from my hand now. One more mouth, one more guard."}],
	"map_area": [{"author": "", "text": "Six places on the map. The tower stands to the north. Not going near it yet."}],
	"records": [{"author": "", "text": "Archive shelf built. Read HALE, ORSA, KASPAR and NIN all night. I am not the first to get this far."}],
	"mantis": [{"author": "", "text": "Mantis built. Our first machine that fights."}],
	"rifle": [{"author": "", "text": "Rifle made from the tower pattern."}],
	"watchers": [{"author": "", "text": "Surveillance drone down. No pilot inside. Only an old punched tape, very like ours."}],
	"warden": [
		{"author": "", "text": "WARDEN down."},
		{"author": "ARK", "text": "No orbital scan over the valley since the WARDEN fell. Doctrine changed: preparing a deployment of many."},
	],
}

static func deploy_text(profile_id: String) -> String:
	return str(DEPLOY_ENTRIES.get(profile_id, DEPLOY_ENTRY_DEFAULT))

static func lost_text(operator_name: String, cause: String) -> String:
	var reason := cause.strip_edges()
	if reason.is_empty():
		reason = "unknown"
	return "Contact with %s lost. Cause: %s. Journal kept." % [operator_name, reason]
