class_name Tiefe
## Steigerung des endlosen Abstiegs. Sohle 1 bis 3 sind von Hand gestimmt, danach waechst alles gleichmaessig vervielfachend.
const LEBEN := [1.0, 1.65, 2.6]
const SCHADEN := [1.0, 1.3, 1.65]
const LEBEN_JE := 1.40
const SCHADEN_JE := 1.25
static func leben(sohle: int) -> float: return LEBEN[sohle - 1] if sohle <= 3 else LEBEN[2] * pow(LEBEN_JE, sohle - 3)
static func schaden(sohle: int) -> float: return SCHADEN[sohle - 1] if sohle <= 3 else SCHADEN[2] * pow(SCHADEN_JE, sohle - 3)

## Ab Sohle 2 kommt je Sohle eine dazu, die Spielerin waehlt aus zweien. mod wirkt im Kampf, lauf ausserhalb.
const VERWERFUNGEN := {
	"harter_berg": {"name": "Harter Berg", "text": "Gegner beginnen mit 8 Deckung, tiefer unten mit mehr.", "mod": {"gegner_deckung": 8}},
	"matte_wetter": {"name": "Matte Wetter", "text": "Dünne Luft beginnt schon nach 8 Karten im Zug.", "mod": {"duenne_luft": 8}},
	"nasses_holz": {"name": "Nasses Holz", "text": "Stützen splittern um 1 mehr.", "mod": {"splittern": 1}},
	"sinterwasser": {"name": "Sinterwasser", "text": "Jeder Gegner verliert je Zug 1 Riss mehr.", "mod": {"sinter": 1}},
	"staubige_strecke": {"name": "Staubige Strecke", "text": "Zu Kampfbeginn: 2 Staub in den Ziehstapel.", "haken": [["kampfstart", [["staub_zieh", 2]]]]},
	"unruhiger_berg": {"name": "Unruhiger Berg", "text": "Die Unruhe beginnt schon nach 7 Zügen.", "mod": {"unruhe": 7}},
	"knappes_oel": {"name": "Knappes Öl", "text": "Am Füllort heilst du ein Drittel weniger.", "lauf": {"rast_p": -33}},
	"alte_rechnung": {"name": "Alte Rechnung", "text": "Der Trödler verlangt 40 % mehr.", "lauf": {"preis_p": 40}},
}
