use tm

select * from sys.schemas

create schema postNov26--x

select * 
	,'select * into postNov26.'+table_name+' from dbo.'+table_name
	from information_schema.tables where table_schema='dbo' and table_name not like 'temp%' and table_name not like '%bak2%' and table_name not like '%bak[_]2%'
	order by table_name

select * from INFORMATION_SCHEMA.tables where table_schema='postJul26'

select * into postNov26.anchorChangeLog from dbo.anchorChangeLog
select * into postNov26.bloodlines from dbo.bloodlines
select * into postNov26.chaff from dbo.chaff
select * into postNov26.characterBloodlines from dbo.characterBloodlines
select * into postNov26.characterCorruptionEvents from dbo.characterCorruptionEvents
select * into postNov26.characterCPEvents from dbo.characterCPEvents
select * into postNov26.characterCultures from dbo.characterCultures
select * into postNov26.characterLoadExceptions from dbo.characterLoadExceptions
select * into postNov26.characters from dbo.characters
select * into postNov26.characterSkills from dbo.characterSkills
select * into postNov26.cultures from dbo.cultures
select * into postNov26.eventsWithDates from dbo.eventsWithDates
select * into postNov26.games from dbo.games
select * into postNov26.loreAbbrev from dbo.loreAbbrev
select * into postNov26.parsedCharacterBlob from dbo.parsedCharacterBlob
select * into postNov26.parsedprogressionBlob from dbo.parsedprogressionBlob
select * into postNov26.playerIPEvents from dbo.playerIPEvents
select * into postNov26.players from dbo.players
select * into postNov26.rawCpData from dbo.rawCpData
select * into postNov26.rawEvents from dbo.rawEvents
select * into postNov26.rawLores from dbo.rawLores
select * into postNov26.rawSkills from dbo.rawSkills
select * into postNov26.religions from dbo.religions
select * into postNov26.skills from dbo.skills
select * into postNov26.tickets from dbo.tickets