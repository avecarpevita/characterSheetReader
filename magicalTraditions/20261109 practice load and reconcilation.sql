use tm

--[1] load the existing master sheet 
	--[https://docs.google.com/spreadsheets/d/1njXWX81Tvc4YsSLDsVtHZkKV1wjcTMsPLe4IZMLkw-w/edit?gid=0#gid=0]


drop table if exists #master
create table #master (
	characterId char(5) not null
	,realName varchar(255) not null
	,characterName varchar(255) not null
	,tradition varchar(25) not null
	,practiceCount int not null
	,gameDetail varchar(4000) not null
	
)
alter table #master add primary key clustered(realName,characterName,tradition)
bulk insert #master from 'C:\characterSheetReader\magicalTraditions\masterSnapshot20261109.tsv' with(datafiletype='char',firstrow=4)

--make sure I see row 4
select top 100 * from #master where realName like 'Aaron Roth%'
--get count and smell
select count(*) from #master--191 smells right

--[2] load the practices (ALL) to determine adds to the master sheet 
	--use this [https://docs.google.com/spreadsheets/d/1VrPEhGWid-K_pD2tMcqOJnFN2PKk1nHdkBA2W0TrKA8/edit?gid=1679728161#gid=1679728161]
	--export as .tsv
	--edit in notepad and add a CRLF
	
drop table if exists #newPractices
create table #newPractices (
	[timestamp] datetime not null
	,email varchar(255) not null
	,realName varchar(255) not null
	,characterName varchar(255) not null
	,game varchar(255) not null
	,tradition varchar(255) not null
	,practiceWhen varchar(255) not null
	,oocRules varchar(4000) not null
	,participant01 varchar(1000) not null
	,participant02 varchar(1000) not null
	,participant03 varchar(1000) not null
	,participant04 varchar(1000) not null
	,participant05 varchar(1000) not null
	,participant06 varchar(1000) not null
	,participant07 varchar(1000) not null
	,participant08 varchar(1000) not null
	,participant09 varchar(1000) not null
	,participant10 varchar(1000) not null
	,participant11 varchar(1000) not null
	,participant12 varchar(1000) not null
	,participant13 varchar(1000) not null
	,participant14 varchar(1000) not null
	,participant15 varchar(1000) not null
	,participant16 varchar(1000) not null
	,participant17 varchar(1000) not null
	,participant18 varchar(1000) not null
	,participant19 varchar(1000) not null
	,participant20 varchar(1000) not null
	)
--alter table #newPractices add primary key clustered(game,tradition,realName,practicewhen)
bulk insert #newPractices from 'C:\characterSheetReader\magicalTraditions\practicesSnapshot20261109.tsv' with(datafiletype='char',firstrow=2, rowterminator='\n')--26

select * from #newPractices order by try_cast(timestamp as datetime)--38 looks right


--EYEBALL THEM HERE FOR LESS THAN 10!!!
--EYEBALL THEM HERE FOR LESS THAN 10!!!
--EYEBALL THEM HERE FOR LESS THAN 10!!!
--EYEBALL THEM HERE FOR LESS THAN 10!!!
--EYEBALL THEM HERE FOR LESS THAN 10!!!

--[3]--note the max cutoff from #practicesToDate for future use
select * from #newPractices order by [timestamp] desc--2026-11-03 22:03:43.000

--[4]--delete previous practices, and practices that did not complete oocRules
select distinct oocRules from #newPractices--there's a practice not in compliance

select * from #newPractices where oocRules<>'Concentration (pg. 338), Bestowed Effects. (pg. 336), Parry, Dodge, Willpower and Resist (pg. 335), When Mana and Health recover naturally (pg. 133), Delivery methods, with a particular focus on Touch (pg. 330)'
	and timestamp>'2026-07-24 12:11:45.000'--0
delete #newPractices where oocRules<>'Concentration (pg. 338), Bestowed Effects. (pg. 336), Parry, Dodge, Willpower and Resist (pg. 335), When Mana and Health recover naturally (pg. 133), Delivery methods, with a particular focus on Touch (pg. 330)'
	and timestamp>'2026-07-24 12:11:45.000'




--[5]--explode #newPractices
drop table if exists #newPracticesExploded
;with cte as (
select game,tradition,participant01 as participant	from #newPractices
union select game,tradition,participant02 as participant	from #newPractices
union select game,tradition,participant03 as participant	from #newPractices
union select game,tradition,participant04 as participant	from #newPractices
union select game,tradition,participant05 as participant	from #newPractices
union select game,tradition,participant06 as participant	from #newPractices
union select game,tradition,participant07 as participant	from #newPractices
union select game,tradition,participant08 as participant	from #newPractices
union select game,tradition,participant09 as participant	from #newPractices
union select game,tradition,participant10 as participant	from #newPractices
union select game,tradition,participant11 as participant	from #newPractices
union select game,tradition,participant12 as participant	from #newPractices
union select game,tradition,participant13 as participant	from #newPractices
union select game,tradition,participant14 as participant	from #newPractices
union select game,tradition,participant15 as participant	from #newPractices
union select game,tradition,participant16 as participant	from #newPractices
union select game,tradition,participant17 as participant	from #newPractices
union select game,tradition,participant18 as participant	from #newPractices
union select game,tradition,participant19 as participant	from #newPractices
union select game,tradition,participant20 as participant	from #newPractices
)
,cte2 as (
	select * from cte where participant<>''
	)
select left(participant,5) characterId
	,substring(participant,6,255) nameInfoRaw
	,convert(varchar(255),null) characterName
	,convert(varchar(255),null) playerName
	,* 
	into #newPracticesExploded
	from cte2

update #newPracticesExploded set nameInfoRaw=ltrim(rtrim(NameInfoRaw))	
update #newPracticesExploded set characterId='8VNNK',characterName='Cowardice Menagerie',playerName='John Tarbuskovich' where nameInfoRaw='Cowardice - John Tarbuskovich'
update #newPracticesExploded set characterId='8ZMXP',characterName='El',playerName='Ashley Jones'  where nameInfoRaw='El - Ashley Jones'
update #newPracticesExploded set characterId='8ZE4A' where nameInfoRaw in ('Cyren Ithilden - Alejandro (Alex) Gonzalez','Cyren Ithildin-Alejandro Gonzalez')
update #newPracticesExploded set characterId='8WN9G' where nameInfoRaw='Quincy - Trevor Ryan'
update #newPracticesExploded set characterId='79WK6' where nameInfoRaw='Alistair - Will von Muener'
update #newPracticesExploded set characterId='7VM9P' where nameInfoRaw='Stefania Nomika - Nathaneiel Goodrien'
update #newPracticesExploded set characterId='8NQQR' where nameInfoRaw='Rocco Bellamy - Dylan Yanke'
update #newPracticesExploded set characterId='8ZPMK' where nameInfoRaw='Par''thos - Ari Fitzer'
update #newPracticesExploded set characterId='7WNNQ' where nameInfoRaw='Melkora - Maddy Christensen'
update #newPracticesExploded set characterId='7WNNQ' where nameInfoRaw='Melkora - Maddy Christensen'
update #newPracticesExploded set characterId='8M9NJ' where nameInfoRaw='Skullmaggot - Andrew Frejek'
update #newPracticesExploded set characterId='76QD5' where nameInfoRaw='Jaerial - Jones Mccloskey'
update #newPracticesExploded set characterId='76QD5' where nameInfoRaw='Jaerial - Jones Mccloskey'
update #newPracticesExploded set characterId='7M4X5' where nameInfoRaw='Kimber Inisegen - Michel Wong'
update #newPracticesExploded set characterId='8M9NJ' where nameInfoRaw='Skull Maggot - Andrew Frejek'


update n
	set n.characterId=upper(n.characterId)
		,n.nameInfoRaw=ltrim(rtrim(n.nameInfoRaw))
		,n.characterName=r.characterName
		,n.playerName=r.playerName
	from #newPracticesExploded n
		join rawCPData r on r.characterId=n.characterId
update n
	set n.characterId=upper(n.characterId)
		,n.nameInfoRaw=ltrim(rtrim(n.nameInfoRaw))
		,n.characterName=r.characterName
		,n.playerName=r.playerName
	from #newPracticesExploded n
		join postJul26.rawCPData r on r.characterId=n.characterId
update n
	set n.characterId=upper(n.characterId)
		,n.nameInfoRaw=ltrim(rtrim(n.nameInfoRaw))
		,n.characterName=r.characterName
		,n.playerName=r.playerName
	from #newPracticesExploded n
		join postMay26.rawCPData r on r.characterId=n.characterId
update n
	set n.characterId=upper(n.characterId)
		,n.nameInfoRaw=ltrim(rtrim(n.nameInfoRaw))
		,n.characterName=r.characterName
		,n.playerName=r.playerName
	from #newPracticesExploded n
		join postApr26.rawCPData r on r.characterId=n.characterId


	

--fix script
select 'update #newPracticesExploded set characterId=''taco'' where nameInfoRaw='''+nameInfoRaw+'''',*   from #newPracticesExploded where characterName is null--4

		 

--[5]--explode #master
drop table if exists #masterExploded
select m.*
	,ltrim(rtrim(x.[value])) as game
	into #masterExploded
	from #master m
		cross apply string_split(m.gameDetail,',') x
create unique clustered index x on #masterExploded(game,tradition,characterId)

--[6]--combine #newPracticesExploded and #masterExploded
drop table if exists #revisedMasterExploded
select characterId,game,tradition 
	into #revisedMasterExploded
	from #newPracticesExploded
union select characterId,game,tradition from #masterExploded
create unique clustered index x on #revisedMasterExploded(game,tradition,characterId)

--[7]--rollup into #newMaster
drop table if exists #newMaster
select r.characterId	
	,min(c.playerName) realName
	,min(c.characterName) characterName
	,r.tradition
	,count(*) practiceCount
	,string_agg(game,', ') gameDetail
	into #newMaster
	from #revisedMasterExploded r
		left join rawCpData c on c.characterId=r.characterId
	group by r.characterId,r.tradition
	order by 2,4

--[8]--dump this into the master (after backing up the master)
select * from #newMaster order by realName,characterName
--#revisedMasterExploded

delete #newMaster where realName is null


--determine pyromancy candidates
/*

Skills Required:	R. Lore - Pyromancy
Apprentice Magic: Sorcery and/or Warding

*/

drop table if exists #check
select n.characterId
	,convert(char(35),n.realName) realName
	,convert(char(35),n.characterName) characterName
	,string_agg(case when rawSkill like '%lore%pyro%'  then rawSkill 
		when rawSkill like '%Sorcery%' then rawSkill
		end,' | ') skills
	into #check
	from #newMaster n 
	join rawSkills r on r.characterId=n.characterId
	where n.practiceCount>=3 and n.tradition like '%pyro%' 
	group by n.characterId,n.realName,n.characterName
	order by 3

--these are my 5 candidates

select c.characterId,c.realName,c.characterName
	,r.email
	from #check c join rawCpData r on r.characterId=c.characterId
	order by characterName

characterId realName                            characterName                       email
----------- ----------------------------------- ----------------------------------- ----------------------------------------------------------------------------------------------------
8ZE4A       Alejandro Gonzalez                  Cyren Ithildin                      axgm19@gmail.com
756NV       Trevor Poteet                       Karidan Silni                       Poteetwrstlr@gmail.com
8QYG9       Melissa Melendez                    Major Zelmira Caranthand Velyrone N mthomas21522@gmail.com
8DMRY       Jennifer Klasing                    Margot Hawthorne                    jenklasing@gmail.com
7E9GR       Josh Sandoval                       Mirage of the Black Sands           jsandoval799@gmail.com



--getting the numbers for tenebrimancy, aethermancy, lithoturgy, lucenturgy

drop table if exists #check
select n.characterId
	,convert(char(35),n.realName) realName
	,convert(char(35),n.characterName) characterName
	,string_agg(case when rawSkill like '%lore%tene%'  then rawSkill 
		when rawSkill like '%divin%' and rawskill not like '%lore%' then rawSkill
		when rawSkill like '%necro%' and rawskill not like '%lore%' then rawSkill
		end,' | ') skills
	,min(n.practiceCount) practiceCount
	into #check
	from #newMaster n 
	join rawSkills r on r.characterId=n.characterId
	where n.practiceCount>=3 and n.tradition like '%tene%' 
	group by n.characterId,n.realName,n.characterName
	order by 3
	--total of 4 for teneb -- order 6 more rings

drop table if exists #check
select n.characterId
	,convert(char(35),n.realName) realName
	,convert(char(35),n.characterName) characterName
	,string_agg(case when rawSkill like '%lore%aeth%'  then rawSkill 
		when rawSkill like '%sorc%' and rawskill not like '%lore%' then rawSkill
		when rawSkill like '%ward%' and rawskill not like '%lore%' then rawSkill
		end,' | ') skills
	,min(n.practiceCount) practiceCount
	into #check
	from #newMaster n 
	join rawSkills r on r.characterId=n.characterId
	where n.practiceCount>=3 and n.tradition like '%aeth%' 
	group by n.characterId,n.realName,n.characterName
	order by 3
	--5--order 6 more yellow rings

drop table if exists #check
select n.characterId
	,convert(char(35),n.realName) realName
	,convert(char(35),n.characterName) characterName
	,string_agg(case when rawSkill like '%lore%lith%'  then rawSkill 
		when rawSkill like '%sorc%' and rawskill not like '%lore%' then rawSkill
		when rawSkill like '%ward%' and rawskill not like '%lore%' then rawSkill
		when rawSkill like '%chan%' and rawskill not like '%lore%' then rawSkill
		when rawSkill like '%alch%' and rawskill not like '%lore%' then rawSkill
		end,' | ') skills
	,min(n.practiceCount) practiceCount
	into #check
	from #newMaster n 
	join rawSkills r on r.characterId=n.characterId
	where n.practiceCount>=3 and n.tradition like '%lith%' 
	group by n.characterId,n.realName,n.characterName
	order by 3
	--2 for lith -- order 4 green rings


drop table if exists #check
select n.characterId
	,convert(char(35),n.realName) realName
	,convert(char(35),n.characterName) characterName
	,string_agg(case when rawSkill like '%lore%luce%'  then rawSkill 
		when rawSkill like '%divi%' and rawskill not like '%lore%' then rawSkill
		when rawSkill like '%chan%' and rawskill not like '%lore%' then rawSkill
		when rawSkill like '%alch%' and rawskill not like '%lore%' then rawSkill
		end,' | ') skills
	,min(n.practiceCount) practiceCount
	into #check
	from #newMaster n 
	join rawSkills r on r.characterId=n.characterId
	where n.practiceCount>=3 and n.tradition like '%luce%' 
	group by n.characterId,n.realName,n.characterName
	order by 3
	--5 for lucen -- order 7 white rings