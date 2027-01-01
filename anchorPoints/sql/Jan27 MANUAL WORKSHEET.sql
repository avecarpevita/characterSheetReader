use tm

select top 100 * from anchorChangelog where playerName like '%Raines%'

update a
	set pointChange=0, notes='canceled 2026.12.01'
	from anchorChangeLog a where id=3122


select top 100 * from anchorChangelog order by 1 desc

select top 100 * from anchorChangelog where playerName like '%Colt%'

select top 100 * from rawCPData where characterId='8GGZM'
select top 100 * from rawCPData where playerName like '%jonathan%'--76GGG
select top 100 * from rawCPData where playerName like '%kay%'--7WNVA

select top 100 * from anchorChangelog where playerName like '%kit%'
select top 100 * from anchorChangelog where playerName like '%ethan%'--7BDKY


insert into anchorChangeLog (playerName,email,timestamp,eventType,eventName,timeSlot,pointchange,sourceFile,characterId)
	select playerName,email,getdate() timestamp,'C' eventType,'Event 96 January 2027' eventName,'Saturday Night (01/09), 7:30pm -- 1 AP' timeSlot,1 pointchange,'manual 20261229' sourceFile,characterId 
		from rawCpData where characterId in ('8GGZM','7BDKY','7WNVA','76GGG')


select top 100 * from rawSkills where rawSkill like '%flora%'


select top 100 * from anchorChangelog where playerName like '%Melissa%'

insert into anchorChangeLog (playerName,email,timestamp,eventType,eventName,timeSlot,pointchange,sourceFile,characterId)
	select playerName,email,getdate() timestamp,'C' eventType,'Event 95 December 2026' eventName,'Saturday Night dolly manual' timeSlot,1 pointchange,'manual 20261231' sourceFile,characterId 
		from rawCpData where characterId in ('8QYG9')
