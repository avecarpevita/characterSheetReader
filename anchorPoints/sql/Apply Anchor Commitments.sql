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

exec applyAnchorCommitments @file='c:\characterSheetReader\anchorpoints\data\jan27.tsv'
	, @eventName='Event 96 January 2027'
	, @possibleShifts='Friday Night (01/08), 8:30pm -- 1 NLP|Friday Night (01/08), 8:30pm -- 2 AP|Saturday Night (01/09), 5:00pm -- 1 AP|Saturday Night (01/09), 7:30pm -- 1 AP'
	--, @doublePointSlots=null, @triplePointSlots=null
	, @whitelistCharacterIdList='8KGEM'


select * from anchorChangeLog where eventName='Event 96 January 2027' order by timeSlot--122 smells right


select * from anchorChangeLog a where eventName='Event 96 January 2027' and not exists (select null from rawCpData r where r.characterId=a.characterid)--Jason Jahromi

exec buildAnchorPointSheet--use this to update the private master


