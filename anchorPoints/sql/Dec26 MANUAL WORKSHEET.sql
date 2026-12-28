use tm

select top 100 * from anchorChangelog where playerName like '%Raines%'

update a
	set pointChange=0, notes='canceled 2026.12.01'
	from anchorChangeLog a where id=3122


select top 100 * from anchorChangelog order by 1 desc

select top 100 * from anchorChangelog where playerName like '%Colt%'

insert into anchorChangeLog (playerName,email,timestamp,eventType,eventName,timeSlot,pointchange,sourceFile,characterId)
	select playerName,email,getdate() timestamp,'C' eventType,'Event 95 December 2026' eventName,'Saturday Night (12/12), 7:30pm, 1 AP' timeSlot,1 pointchange,'manual 20261210' sourceFile,characterId 
		from anchorChangeLog where id=1196

--manual entries for special tasks
	--(trainer npcs) Shoshi, Colt, Amy, Cassidy
	--(assassin targets) Lisa, Dan
	--(ghosts) - Max, Aurum, Jeff

--substract for the AP mod

select top 100 * from anchorChangeLog where playerName like '%shoshi%'
insert into anchorChangeLog (playerName,email,timestamp,eventType,eventName,timeSlot,pointchange,sourceFile,characterId)
	select playerName,email,getdate() timestamp,'C' eventType,'Event 95 December 2026' eventName,'special' timeSlot,1 pointchange,'manual 20261215' sourceFile,characterId 
		from anchorChangeLog where id=1197

select top 100 * from anchorChangeLog where playerName like '%colt%'
insert into anchorChangeLog (playerName,email,timestamp,eventType,eventName,timeSlot,pointchange,sourceFile,characterId)
	select playerName,email,getdate() timestamp,'C' eventType,'Event 95 December 2026' eventName,'special' timeSlot,1 pointchange,'manual 20261215' sourceFile,characterId 
		from anchorChangeLog where id=1196

select top 100 * from anchorChangeLog where playerName like '%Amy%'
insert into anchorChangeLog (playerName,email,timestamp,eventType,eventName,timeSlot,pointchange,sourceFile,characterId)
	select playerName,email,getdate() timestamp,'C' eventType,'Event 95 December 2026' eventName,'special' timeSlot,1 pointchange,'manual 20261215' sourceFile,characterId 
		from anchorChangeLog where id=1195

select top 100 * from anchorChangeLog where playerName like '%cassi%'
insert into anchorChangeLog (playerName,email,timestamp,eventType,eventName,timeSlot,pointchange,sourceFile,characterId)
	select playerName,email,getdate() timestamp,'C' eventType,'Event 95 December 2026' eventName,'special' timeSlot,1 pointchange,'manual 20261215' sourceFile,characterId 
		from anchorChangeLog where id=2671


select top 100 * from anchorChangeLog where playerName like '%lisa%'
insert into anchorChangeLog (playerName,email,timestamp,eventType,eventName,timeSlot,pointchange,sourceFile,characterId)
	select playerName,email,getdate() timestamp,'C' eventType,'Event 95 December 2026' eventName,'special' timeSlot,1 pointchange,'manual 20261215' sourceFile,characterId 
		from anchorChangeLog where id=2676

select top 100 * from anchorChangeLog where playerName like '%Daniel de%'
insert into anchorChangeLog (playerName,email,timestamp,eventType,eventName,timeSlot,pointchange,sourceFile,characterId)
	select playerName,email,getdate() timestamp,'C' eventType,'Event 95 December 2026' eventName,'special' timeSlot,1 pointchange,'manual 20261215' sourceFile,characterId 
		from anchorChangeLog where id=2171

select top 100 * from anchorChangeLog where playerName like '%max%'
insert into anchorChangeLog (playerName,email,timestamp,eventType,eventName,timeSlot,pointchange,sourceFile,characterId)
	select playerName,email,getdate() timestamp,'C' eventType,'Event 95 December 2026' eventName,'special' timeSlot,1 pointchange,'manual 20261215' sourceFile,characterId 
		from anchorChangeLog where id=2637


select top 100 * from anchorChangeLog where playerName like '%aurum%'
insert into anchorChangeLog (playerName,email,timestamp,eventType,eventName,timeSlot,pointchange,sourceFile,characterId)
	select playerName,email,getdate() timestamp,'C' eventType,'Event 95 December 2026' eventName,'special' timeSlot,1 pointchange,'manual 20261215' sourceFile,characterId 
		from anchorChangeLog where id=2704

	select top 100 * from anchorChangeLog where playerName like '%jeff%'
insert into anchorChangeLog (playerName,email,timestamp,eventType,eventName,timeSlot,pointchange,sourceFile,characterId)
	select playerName,email,getdate() timestamp,'C' eventType,'Event 95 December 2026' eventName,'special' timeSlot,1 pointchange,'manual 20261215' sourceFile,characterId 
		from anchorChangeLog where id=2467



select top 100 * from anchorChangeLog where playerName like '%zach%'
insert into anchorChangeLog (playerName,email,timestamp,eventType,eventName,timeSlot,pointchange,sourceFile,characterId)
	select playerName,email,getdate() timestamp,'S' eventType,'Event 95 December 2026' eventName,'AP Mod' timeSlot,-5 pointchange,'manual 20261215' sourceFile,characterId 
		from anchorChangeLog where id=2207

select top 100 * from anchorChangeLog where playerName like '%adri%'
insert into anchorChangeLog (playerName,email,timestamp,eventType,eventName,timeSlot,pointchange,sourceFile,characterId)
	select playerName,email,getdate() timestamp,'S' eventType,'Event 95 December 2026' eventName,'AP Mod' timeSlot,-5 pointchange,'manual 20261215' sourceFile,characterId 
		from anchorChangeLog where id=3151

select top 100 * from anchorChangeLog where playerName like '%kit%'
insert into anchorChangeLog (playerName,email,timestamp,eventType,eventName,timeSlot,pointchange,sourceFile,characterId)
	select playerName,email,getdate() timestamp,'S' eventType,'Event 95 December 2026' eventName,'AP Mod' timeSlot,-5 pointchange,'manual 20261215' sourceFile,characterId 
		from anchorChangeLog where id=3057

select top 100 * from anchorChangeLog where playerName like '%etha%'
insert into anchorChangeLog (playerName,email,timestamp,eventType,eventName,timeSlot,pointchange,sourceFile,characterId)
	select playerName,email,getdate() timestamp,'S' eventType,'Event 95 December 2026' eventName,'AP Mod' timeSlot,-5 pointchange,'manual 20261215' sourceFile,characterId 
		from anchorChangeLog where id=2458

select top 100 * from anchorChangeLog where playerName like '%berlin%'
insert into anchorChangeLog (playerName,email,timestamp,eventType,eventName,timeSlot,pointchange,sourceFile,characterId)
	select playerName,email,getdate() timestamp,'S' eventType,'Event 95 December 2026' eventName,'AP Mod' timeSlot,-5 pointchange,'manual 20261215' sourceFile,characterId 
		from anchorChangeLog where id=3106

exec buildAnchorPointSheet



select top 100 * from anchorChangelog where playerName like '%Meza%'

insert into anchorChangeLog (playerName,email,timestamp,eventType,eventName,timeSlot,pointchange,sourceFile,characterId,notes)
	select playerName,email,getdate() timestamp,'C' eventType,'Event 94 November 2026' eventName,timeSlot, pointchange,'manual 20261221' sourceFile,characterId,'belt flags again'
		from anchorChangeLog where id=2526

select top 100 * from anchorChangelog where playerName like '%shosh%'

update a
	set pointChange=0, notes='walked it back'
	from anchorChangeLog a where id=3172




select top 100 * from anchorChangelog where playerName like '%Dost%'

insert into anchorChangeLog (playerName,email,timestamp,eventType,eventName,timeSlot,pointchange,sourceFile,characterId)
	select playerName,email,getdate() timestamp,'C' eventType,'Event 95 December 2026' eventName,'Saturday Night (12/12), 7:30pm, 1 AP' timeSlot,1 pointchange,'manual 20261222' sourceFile,characterId 
		from anchorChangeLog where id=2604