-- Transport + mode control for whichever supported player (Music or Spotify) is
-- active. Called by the widget via the /run/ endpoint with one argument:
--   playpause (default) | next | previous | shuffle | repeat
-- shuffle toggles; repeat cycles (Music: off -> all -> one -> off; Spotify: on/off,
-- since it has no "repeat one"). Shuffle/repeat need per-app terms, so each app is
-- handled in its own tell block.
on run argv
	set cmd to "playpause"
	if (count of argv) > 0 then set cmd to item 1 of argv
	set activeApp to activePlayer()
	if activeApp is "Music" then
		controlMusic(cmd)
	else if activeApp is "Spotify" then
		controlSpotify(cmd)
	end if
end run

-- The app that is playing right now, otherwise a paused one (the one shown last if
-- both are paused), otherwise "". Same rule as isMusicPlaying() in
-- getMusicData.applescript, so the buttons act on the player the widget is showing.
on activePlayer()
	set pausedApp to ""
	set lastApp to lastShownApp()
	repeat with anApp in {"Music", "Spotify"}
		tell application "System Events" to set isRunning to (name of processes) contains anApp
		if isRunning then
			try
				using terms from application "Music"
					tell application anApp
						if player state is playing then
							return (anApp as string)
						else if player state is paused and (pausedApp is "" or (anApp as string) is lastApp) then
							set pausedApp to (anApp as string)
						end if
					end tell
				end using terms from
			end try
		end if
	end repeat
	return pausedApp
end activePlayer

-- Read from the state cache getMusicData.applescript keeps.
on lastShownApp()
	try
		return do shell script "/usr/libexec/PlistBuddy -c 'Print :musicApp' \"$HOME/.config/ubersicht/music-widget/songMeta.plist\""
	on error
		return ""
	end try
end lastShownApp

on controlMusic(cmd)
	tell application "Music"
		if cmd is "next" then
			next track
		else if cmd is "previous" then
			previous track
		else if cmd is "shuffle" then
			set shuffle enabled to not (shuffle enabled)
		else if cmd is "repeat" then
			if (song repeat) is off then
				set song repeat to all
			else if (song repeat) is all then
				set song repeat to one
			else
				set song repeat to off
			end if
		else
			playpause
		end if
	end tell
end controlMusic

-- Spotify's commands are written as raw codes because its own words ("next track")
-- come from its dictionary: on a Mac without Spotify they are a syntax error that
-- stops this whole script from compiling, so the Music controls would fail too.
on controlSpotify(cmd)
	tell application "Spotify"
		if cmd is "next" then
			«event spfyNext» -- next track
		else if cmd is "previous" then
			«event spfyPrev» -- previous track
		else if cmd is "shuffle" then
			set «property pShu» to not «property pShu» -- shuffling
		else if cmd is "repeat" then
			set «property pRep» to not «property pRep» -- repeating
		else
			«event spfyPlPs» -- playpause
		end if
	end tell
end controlSpotify
