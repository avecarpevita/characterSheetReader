use tm

--how clean is the load--compare postJul26 to this build ("postSep26")
select count(*) from rawCpData--5188
	where characterId is null--0
select count(*) from postJul26.rawCpData--4808
	where characterId is null--0

	
--how many are missing in this build that were in the last build

--get characters played in the last 3 events
drop table if exists #lastBuild
;with cte_charactersLast3Games as (
select c.playerName,c.characterName,c.characterId
	,try_cast(spentCp as int) spentCp
	,try_cast(corruption as int) corruption
	,e.eventName rawEventName
	,dbo.cleanRawEventName(e.eventName,e.eventDate) eventName
	,e.eventDate as rawEventDate
	,try_cast(e.eventDate as date) eventDate
	,(select count(*) from rawEvents ri where c.playerName=ri.playerName and c.characterName=ri.characterName and ri.eventName like '%event%') numEvents
	,culture,religion,bloodline,[ip]
	,email
	from postJul26.rawCpData c
		join postJul26.rawEvents e on c.playerName=e.playerName and c.characterName=e.characterName
		)
select * 
	into #lastBuild from cte_charactersLast3Games
		where eventName is not null
drop table if exists #x
select distinct rawEventName,rawEventDate,eventName,eventDate into #x from #lastBuild e
create unique clustered index rr on #x(rawEventName,rawEventDate)
update e
	set eventDate=dbo.getEventDate(eventName,try_cast(e.rawEventDate as date))
	from #x e
update w
	set w.eventDate=x.eventDate
	from #lastBuild w join #x x on x.rawEventName=w.rawEventName and x.rawEventDate=x.rawEventDate
--#lastBuild order by eventName desc
--select * from #x order by eventName desc
delete #lastBuild where eventName<'Event 90 April 2026'
delete #lastBuild where eventName='Event 9 October 2012'
;with cte as (select *,row_number() over(partition by playerName,characterName order by eventName desc) rn from #lastBuild) delete cte where rn>1
select eventName,count(*) from #lastBuild group by eventName order by 1 desc	

select * from #lastBuild l where not exists (select null from rawCpData r where r.characterId=l.characterId) and spentCP>50
/*
Travers Capps	Remnus Pandrego	7MZQQ -- this was a "copy"
*/
drop table if exists #reProcess
select distinct 'C:/Users/scott.ross/AppData/Local/Microsoft/WindowsApps/python3.13.exe c:/characterSheetReader/python/tmProcessAllSheets.py "-s'+rtrim(left(l.playerName,patindex('% %',l.playername)))+'" "-e'+rtrim(left(l.playerName,patindex('% %',l.playername)))+'"' as codeline
	 from #lastBuild l where not exists (select null from rawCpData r where r.characterId=l.characterId) 
		and spentCP>50


select top 100 * from rawCPData where characterId='7ZVK4'

drop table if exists #e
select *,dbo.getEventDate(eventName,eventDate) as cleanEventdate into #e from postJul26.rawEvents

select cleanEventdate,count(*)  from postJul26.rawCpData a join #e e on e.characterId=a.characterId and e.cleanEventdate is not null
	where not exists (select null from rawCPData n where n.characterId=a.characterId)
	group by cleanEventDate order by 1 desc
	--small numbers all around

	/*
--fix any temp characterids
update c
	set c.characterId=a.characterId
	from rawCPData c
		join postJul26.rawCpData a on a.playerName=c.playerName and a.characterName=c.characterName
		where c.characterId like 'T%' and a.characterId not like 'T%'--13
update c
	set c.characterId=a.characterId
	from rawCPData c
		join postApr26.rawCpData a on a.playerName=c.playerName and a.characterName=c.characterName
			where c.characterId like 'T%' and a.characterId not like 'T%'
update c
	set c.characterId=a.characterId
	from rawCPData c
		join postFeb26.rawCpData a on a.playerName=c.playerName and a.characterName=c.characterName
			where c.characterId like 'T%' and a.characterId not like 'T%'

--try to reprocess
drop table if exists #reProcess
select distinct 'C:/Users/scott.ross/AppData/Local/Microsoft/WindowsApps/python3.13.exe c:/characterSheetReader/python/tmProcessAllSheets.py "-s'+rtrim(left(a.playerName,patindex('% %',a.playername)))+'" "-e'
	+rtrim(left(a.playerName,patindex('% %',a.playername)))+'"' as codeline
	,a.* 
	into #reProcess
	from postJul26.rawCpData a join #e e on e.characterId=a.characterId and e.cleanEventdate is not null 
	where not exists (select null from rawCPData n where n.characterId=a.characterId)
	and e.cleanEventdate in ('2026.05.01','2026.04.01','2026.02.01')
	and len(rtrim(left(a.playerName,patindex('% %',a.playername))))>=3
union
select distinct 'C:/Users/scott.ross/AppData/Local/Microsoft/WindowsApps/python3.13.exe c:/characterSheetReader/python/tmProcessAllSheets.py "-s'+rtrim(left(a.playerName,patindex('% %',a.playername)))+'" "-e'
	+rtrim(left(a.playerName,patindex('% %',a.playername)))+'"' as codeline
	,a.* 
	from postApr26.rawCpData a join #e e on e.characterId=a.characterId and e.cleanEventdate is not null 
	where not exists (select null from rawCPData n where n.characterId=a.characterId)
	and e.cleanEventdate in ('2026.05.01','2026.04.01','2026.02.01')
	and len(rtrim(left(a.playerName,patindex('% %',a.playername))))>=3
union
select distinct 'C:/Users/scott.ross/AppData/Local/Microsoft/WindowsApps/python3.13.exe c:/characterSheetReader/python/tmProcessAllSheets.py "-s'+rtrim(left(a.playerName,patindex('% %',a.playername)))+'" "-e'
	+rtrim(left(a.playerName,patindex('% %',a.playername)))+'"' as codeline
	,a.* 
	from postfeb26.rawCpData a join #e e on e.characterId=a.characterId and e.cleanEventdate is not null 
	where not exists (select null from rawCPData n where n.characterId=a.characterId)
	and e.cleanEventdate in ('2026.05.01','2026.04.01','2026.02.01')	
	and len(rtrim(left(a.playerName,patindex('% %',a.playername))))>=3

delete #reProcess where spentCp<50--don't care

select distinct codeline from #reProcess order by 1
	*/


--get characters played in the last 3 events
drop table if exists #work
;with cte_charactersLast3Games as (
select c.playerName,c.characterName,c.characterId
	,try_cast(spentCp as int) spentCp
	,try_cast(corruption as int) corruption
	,e.eventName rawEventName
	,dbo.cleanRawEventName(e.eventName,e.eventDate) eventName
	,e.eventDate as rawEventDate
	,try_cast(e.eventDate as date) eventDate
	,(select count(*) from rawEvents ri where c.playerName=ri.playerName and c.characterName=ri.characterName and ri.eventName like '%event%') numEvents
	,culture,religion,bloodline,[ip]
	,email
	from rawCpData c
		join rawEvents e on c.playerName=e.playerName and c.characterName=e.characterName
		)
select * 
	into #work from cte_charactersLast3Games
		where eventName is not null
drop table if exists #x
select distinct rawEventName,rawEventDate,eventName,eventDate into #x from #work e
create unique clustered index rr on #x(rawEventName,rawEventDate)
drop table if exists #x2
update #x
	set eventDate=dbo.getEventDate(eventName,try_cast(e.rawEventDate as date))
	from #x e
update w
	set w.eventDate=x.eventDate
	from #work w join #x x on x.rawEventName=w.rawEventName and x.rawEventDate=x.rawEventDate

select eventName,count(*) from #work group by eventName order by 1 desc--Event 91 April 2026	9--bad on a few


select eventName,count(distinct playerName) playerCount,count(distinct characterName) characterCount from #work 
	where eventName>='Event 91 May 2026'
	group by eventName order by min(eventDate) desc

		
--dedupe to latest event
drop table if exists #deduped
;with cte as (select *,row_number() over(partition by playerName,characterName order by eventDate desc) rn from #work) 
	select * 
		,case 
		when spentCP between 1 and 149 and numEvents<3 then '[tier 1] 0-2 games'
		when spentCP between 1 and 149 then '[tier 2] 3+ games, under 150 CP'
		when spentCp between 150 and 300 then '[tier 3] 150-300 CP'
		when spentCp between 301 and 450 then '[tier 4] 301-450 CP'
		when spentCp between 451 and 600 then '[tier 5] 451-600 CP'
		when spentCp>=601 then '[tier 6] 601+ CP' end as cpGrouping

		into #deduped from cte where rn=1
--dedupe to player
;with cte as (select *,row_number() over(partition by playerName order by spentCP desc) rn2 from #deduped) delete cte where rn2>1
;with cte as (select *,row_number() over(partition by email order by spentCP desc) rn2 from #deduped where email like '%_@%.___') delete cte where rn2>1
create unique clustered index cp on #deduped(playerName) --unique to players
select * from #deduped where email not like '%_@%.___'



--retain only last 3 games (Sep25, Dec25, Jan26)
delete #deduped where eventName<'Event 91 May 2026'

select * from #deduped where spentCp>='300' order by eventDate
select * from #deduped where spentCp>='300' order by spentCp desc

select * from #deduped d  where spentCp>='300' 
	and not exists (select null from anchorChangeLog a where a.characterId=d.characterId)
	order by spentCp desc

select eventName,count(*) 
	from #deduped
	group by eventName
	order by 1 desc

select convert(varchar(30),dbo.cleanRawCulture(culture,bloodline)) culture
	,count(*) [# active main characters]
	from #deduped group by dbo.cleanRawCulture(culture,bloodline) order by 2 desc

select dbo.cleanRawReligion(religion) religion
	,count(*) [# active main characters]
	from #deduped group by dbo.cleanRawReligion(religion) order by 2 desc



--median/avg CP
SELECT DISTINCT
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY spentCP) OVER (PARTITION BY 1) AS MedianValue
FROM
    #deduped;		--114
select avg(spentCp*1.0) from #deduped--120, 139.200517

--bands
declare @total float=(select count(*) from #deduped)
select cpGrouping,count(*) [# active main characters]
	,convert(varchar,convert(numeric(4,1),count(*)/@total*100))+'%' percentageOfPlayers
	from #deduped where cpGrouping is not null
		group by cpGrouping order by 1



select * from #deduped order by spentCp desc


--lores


--[1] determine the r. lores I'm looking for
drop table if exists #rLores
create table #rLores (lore varchar(255) not null primary key clustered
	,cleanLore varchar(255) null
	)
insert into #rLores 
select distinct rawSkill,dbo.cleanRawLore(rawSkill) from rawSkills
	where rawSkill like  '%lore%aeth%'
		or rawSkill like '%lore%hydro%'
		or rawSkill like '%lore%litho%'
		or rawSkill like '%lore%lucen%'
		or rawSkill like '%lore%pyro%'
		or rawSkill like '%lore%teneb%'
		or rawSkill like '%lore%moun%'
		or rawSkill like '%lore%sky%'
		or rawSkill like '%lore%six d%'
		or rawSkill like '%lore%swanw%'
		or rawSkill like '%lore%assass%'
		or rawSkill like '%lore%suffer%'
		or rawSkill like '%lore%blood so%'
		or rawSkill like '%lore%catacom%' 
		or rawSkill like '%lore%magic%the%' 
		or rawSkill like '%lore%ruins of p%' 
		or rawSkill like '%lore%souls%' 
		or rawSkill like '%lore%thinni%' 
		or rawSkill like '%lore%treatis%' 
		or rawSkill like '%lore%world%tree%faith%' 


--select * from #rLores order by 1--inspected, they are all there, but what a mess
update #rlores set cleanLore=replace(cleanLore,'R Lore','R. Lore')
update #rlores set cleanLore=replace(cleanLore,'R.Lore','R. Lore')
update #rlores set cleanLore=replace(cleanLore,'Lore','R. Lore') where cleanLore like 'Lore:%'
select distinct cleanLore from #rLores--19 is correct

drop table if exists #l
select s.*,dbo.cleanRawLore(rawSkill) cleanLore into #l from rawSkills s join #deduped d on s.characterId=d.characterId where rawskill like '%lore%'

select cleanLore,count(*) from #l l 
	where cleanLore not like '%native%' and cleanLore like 'r. lore%' 
	and cleanLore not in (select null from #rLores r where r.cleanLore=l.cleanLore)
	group by cleanLore order by 2 desc

R. Lore: Guerilla Warfare	68
R. Lore: Nightmare	21
R. Lore: Eden	19
R. Lore: Blood Science	15


select characterId,sum(pointchange)	from anchorChangeLog group by characterId


select * from #deduped where playername like 'A%'--Aurum Pallitto

select top 100 * from rawSkills where rawSkill like '%golden%'


#l where cleanLore like '%moth%'
#l where cleanLore like '%smuggling%'
#l where cleanLore like '%portal%'

sel

select * from #deduped d join #l l on d.characterId=l.characterId where cleanLore like '%smugg%' order by spentCP desc

select * from #deduped d join #l l on d.characterId=l.characterId where cleanLore like '%thed%' order by spentCP desc

