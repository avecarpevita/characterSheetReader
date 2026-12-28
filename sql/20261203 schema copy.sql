use tm

select * from sys.schemas

create schema postSep26--x

select * 
	,'select * into postSep26.'+table_name+' from dbo.'+table_name
	from information_schema.tables where table_schema='dbo' and table_name not like 'temp%' and table_name not like '%bak2%' and table_name not like '%bak[_]2%'
	order by table_name

select * from INFORMATION_SCHEMA.tables where table_schema='postJul26'

select * into postSep26.anchorChangeLog from dbo.anchorChangeLog
select * into postSep26.bloodlines from dbo.bloodlines
select * into postSep26.chaff from dbo.chaff
select * into postSep26.characterBloodlines from dbo.characterBloodlines
select * into postSep26.characterCorruptionEvents from dbo.characterCorruptionEvents
select * into postSep26.characterCPEvents from dbo.characterCPEvents
select * into postSep26.characterCultures from dbo.characterCultures
select * into postSep26.characterLoadExceptions from dbo.characterLoadExceptions
select * into postSep26.characters from dbo.characters
select * into postSep26.characterSkills from dbo.characterSkills
select * into postSep26.cultures from dbo.cultures
select * into postSep26.eventsWithDates from dbo.eventsWithDates
select * into postSep26.games from dbo.games
select * into postSep26.loreAbbrev from dbo.loreAbbrev
select * into postSep26.parsedCharacterBlob from dbo.parsedCharacterBlob
select * into postSep26.parsedprogressionBlob from dbo.parsedprogressionBlob
select * into postSep26.playerIPEvents from dbo.playerIPEvents
select * into postSep26.players from dbo.players
select * into postSep26.rawCpData from dbo.rawCpData
select * into postSep26.rawEvents from dbo.rawEvents
select * into postSep26.rawLores from dbo.rawLores
select * into postSep26.rawSkills from dbo.rawSkills
select * into postSep26.religions from dbo.religions
select * into postSep26.skills from dbo.skills
select * into postSep26.tickets from dbo.tickets