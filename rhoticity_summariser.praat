# want to take in an aligned textgrid
# which contains a "words" tier and a "phone" tier
# and a "rhotics" tier and a "coded" tier

# populate a tsv with: 
## speaker, word, vowel, next phoneme, (F1/F2/F3)*(25%/50%/75%),
## rhoticity coding, start time, end time, duration

dir$ = "C:/Users/cassi/Documents/SPhon Lab/rhotic_formant_extraction/"

outFile$ = dir$ + "results.tsv"

# set up header for results TSV
header$ = "speaker" + tab$ + "word" + tab$ + "vowel" + tab$ + "following" + tab$ + "F1.25" + tab$ + "F2.25" + tab$ + "F3.25" + tab$ + "F1.50" + tab$ + "F2.50" + tab$ + "F3.50" + tab$ + "F1.75" + tab$ + "F2.75" + tab$ + "F3.75" + tab$ + "code" + tab$ + "start" + tab$ + "end" + tab$ + "dur" + newline$

# check output file for intrusive environment
if fileReadable: outFile$
	pauseScript: outFile$ + " exists. Overwrite?"
endif
writeFile: outFile$, header$

Create Strings as file list: "files", dir$ + "*_coded.TextGrid"

nFiles = Get number of strings

wordTN = 1
phoneTN = 2
rhoticTN = 3
codedTN = 4

# for each TextGrid file in our list Strings
for n from 1 to nFiles
	# select a textgrid from the Objects window + open
	selectObject: "Strings files"
	filename$ = Get string: n
	basename$ = replace$ (filename$, "_coded.TextGrid", "", 0)
	wavname$ = basename$ + ".wav"

	# load textgrid
	Read from file: dir$ + filename$

	# load audio
	Read from file: dir$ + wavname$
	selectObject: "Sound " + basename$
	To Formant (burg)... 0 5 5000 0.025 50

	# select textgrid
	selectObject: "TextGrid " + basename$ + "_coded"

	rhoticIntNum = Get number of intervals: rhoticTN
	phonIntNum = Get number of intervals: phoneTN

	for i from 1 to rhoticIntNum
		# make sure textgrid is selected
		selectObject: "TextGrid " + basename$ + "_coded"

		# get rhotic start and end time
		rhotStart = Get start time of interval: rhoticTN, i
		rhotEnd = Get end time of interval: rhoticTN, i

		# get current segment from rhotics tier
		intName$ = Get label of interval: rhoticTN, i
		if intName$ <> ""
			## start time, end time, duration
			duration = rhotEnd - rhotStart
			timeone = rhotStart + (0.25 * duration)
			timetwo = rhotStart + (0.5 * duration)
			timethree = rhotStart + (0.75 * duration)

			# speaker comes from filename
			speaker$ = replace$ (basename$, "_interview", "", 0)

			# get word from looking up interval @ midpoint in tier wordTN
			wordNum = Get interval at time: wordTN, rhotStart
			word$ = Get label of interval: wordTN, wordNum
			
			# get identity of following phoneme
			cur = Get interval at time: phoneTN, timethree
			
			# check if we're at last phoneme
			if cur + 1 <= phonIntNum
				folStart = Get start time of interval: phoneTN, cur + 1
				folName$ = ""
				# timethree was still in a vowel and
				# the next phoneme is our R
				if folStart < rhotEnd
					# check if we're 2nd-to-last phoneme
					if cur + 2 <= phonIntNum
						folName$ = Get label of interval: phoneTN, cur + 2
					else
						# if at 2nd-to-last phoneme, empty str
						folName$ = ""
					endif
				else
					folName$ = Get label of interval: phoneTN, cur + 1
				endif
			# if at last phoneme, folName = empty str
			else
				folName$ = ""
			endif
			



			# get auditory judgement
			code = Get interval at time: codedTN, timetwo
			if code == 0
				coded$ = "NA"
			else
				coded$ = Get label of interval: codedTN, code
				if index_regex (coded$, ".*[0-2]")
					coded$ = "NA"
				else
					if index_regex (coded$, "(^a$)|(^p$)")
						if index_regex (coded$, "a")
							coded$ = "absent"
						else
							coded$ = "present"
						endif
					else
						if not index_regex (coded$, "(absent)|(present)|(MA)|(NS)")
							beginPause: "Unrecognised Rhoticity label"
								comment: "Select which label this segment should be: " + coded$
								choice: "Label", 5
									option: "absent"
									option: "present"
									option: "MA"
									option: "NS"
									option: "NA"
							clicked = endPause: "Submit", 1
							coded$ = label$
						endif
					endif
				endif
			endif

			# formants i get below: 
			selectObject: "Formant " + basename$
			foneone = Get value at time... 1 timeone Hertz linear
			ftwoone = Get value at time... 2 timeone Hertz linear
			fthreeone = Get value at time... 3 timeone Hertz linear
			fonetwo = Get value at time... 1 timetwo Hertz linear
			ftwotwo = Get value at time... 2 timetwo Hertz linear
			fthreetwo = Get value at time... 3 timetwo Hertz linear
			fonethree = Get value at time... 1 timethree Hertz linear
			ftwothree = Get value at time... 2 timethree Hertz linear
			fthreethree = Get value at time... 3 timethree Hertz linear

			# append line to nonlinking tsv
			appendFile: outFile$, speaker$, tab$, word$, tab$, intName$, tab$, folName$, tab$, foneone, tab$, ftwoone, tab$, fthreeone, tab$, fonetwo, tab$, ftwotwo, tab$, fthreetwo, tab$, fonethree, tab$, ftwothree, tab$, fthreethree, tab$, coded$, tab$, rhotStart, tab$, rhotEnd, tab$, duration, newline$
		endif
	endfor
endfor

pauseScript: "done!"