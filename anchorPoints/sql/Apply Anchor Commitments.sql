use tm

/* this is the format for the .tsv files
drop table if exists #signupsRaw
create table #signupsRaw (
	timestamp varchar(255)
	,email nvarchar(255)
	,playerName nvarchar(255)
	,characterId nvarchar(255)
	,timeSlots varchar(1000)
	,check1 varchar(100)
	,combat1 varchar(255)
	)
*/

exec applyAnchorCommitments @file='c:\characterSheetReader\anchorpoints\data\dec26.tsv'
	, @eventName='Event 95 December 2026'
	, @possibleShifts='Friday Night (12/11), 8:30pm -- 1 NLP|Friday Night (12/11), 8:30pm -- 2 AP|Saturday Night (12/12), 7:30pm, 1 AP'
	--, @doublePointSlots=null, @triplePointSlots=null
	--, @whitelistCharacterIdList='8MG4R'

select * from anchorChangeLog where eventName='Event 95 December 2026' order by timeSlot--51 smells right


select * from anchorChangeLog a where eventName='Event 95 December 2026' and not exists (select null from rawCpData r where r.characterId=a.characterid)--0

exec buildAnchorPointSheet--use this to update the private master


