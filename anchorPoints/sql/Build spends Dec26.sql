use tm


/*
note, I'm comparing builds/snapshots -- so if sheets are late, it PROBABLY still works
*/

--select * from sys.schemas--postDec25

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
		or rawSkill like '%lore%blind%devo%' 
		or rawSkill like '%lore%WOTC%' 
		or rawSkill like '%lore%War%Cand%' 
		or rawSkill like '%lore%mtn%' 
		or rawSkill like '%lore%6%drag%' 
		or rawSkill like '%lore%mmts%' 
		or (rawSkill like '%lore%geo%tear%' and rawSkill not like '%cav%')
		or rawSkill like '%lore%smuggl%' 
		or rawSkill like '%lore%planes%' 
		or rawSkill like '%lore%thed%hist%' 
		or rawSkill like '%lore%thed%hist%' 
		or (rawSkill like '%lore%trade%'  and rawSkill not like '%legacy%')


--select * from #rLores order by 1--inspected, they are all there, but what a mess
update #rlores set cleanLore=replace(cleanLore,'R Lore','R. Lore')
update #rlores set cleanLore=replace(cleanLore,'R.Lore','R. Lore')
update #rlores set cleanLore=replace(cleanLore,'Lore','R. Lore') where cleanLore like 'Lore:%'
select distinct cleanLore from #rLores--26

--determine delta between this build and last build
--only include people who PLAYED in last event
--you WILL need to update the function C:\characterSheetReader\sql\fn cleanRawEventName.sql
drop table if exists #thisBuildEvent
;with cte as (select * from rawEvents where eventName like '%event 95%')
	,cte2 as (select *,dbo.cleanRawEventName(e.eventName,e.eventDate) cleanEventName from cte e)
	select c.* into #thisBuildEvent 
		from cte2 c
		join rawCPData cp on cp.characterId=c.characterId
		where cleanEventName='Event 95 December 2026'--521 this time -- which smells right from the analysis

		--#thisBuild where characterId='/'
drop table if exists #thisBuild
select distinct s.characterName,s.playerName,s.rawSkill,r.cleanLore,e.characterId
	into #thisBuild 
	from rawSkills s join #thisBuildEvent e on s.characterId=e.characterId
		join #rLores r on r.lore=s.rawSkill
--460


drop table if exists #lastBuild
select distinct s.characterName,s.playerName,s.rawSkill,r.cleanLore,c.characterId
	into #lastBuild 
	from postNov26.rawSkills s 
		join postSep26.rawCPdata c on c.characterId=s.characterId
		join #rLores r on r.lore=s.rawSkill
--942

--this query shows the difference (so far in load)
drop table if exists #work
select *
	into #work
	from #thisBuild t
	where not exists (select null from #lastBuild l where l.characterId=t.characterId and l.cleanLore=t.cleanLore)
	order by 2
	--16 smells right

select * from #work order by 2

--exclude character that did NOT attend last-last event (i.e. Jul26)
select * from #work w
	where not exists (select null from rawEvents e where e.characterName=w.characterName and e.playerName=w.playerName and eventName like '%event 95%')--0
--smelled this, and looks right
delete w from #work w
	where not exists (select null from rawEvents e where e.characterName=w.characterName and e.playerName=w.playerName and eventName like '%event 95%')--0

select * from #work order by playerName

--ONE TIME ONLY -- delete WOTC and Blind Devotion (actually twice for December)
select * from #work where cleanLore like '%blind%'--5
delete #work where cleanLore like '%blind%'--5

select * from #work where cleanLore like '%WOTC%'--35
delete #work where cleanLore like '%WOTC%'--35


--manually identify and delete staff
delete #work where playerName in ('Brian Kibler','Chris Montgomery','Hans Kreiswirth','Nicholas Lippert','Scooter Harper','PJ Williams','Olivia Lizardo','Jeremy Fariss','Caleb Medchill','Gil Ramirez'
,'Zachary Davis','Marc Perel','David Dandridge','Tim Regan','Clint Worley','Richard Choi','Travers Capps','Brandon Best','Cameron Summers','Emmett Furey','Jonathan Young','Matthew Salus','Pavana Somisetty','Salvador Rodriguez','Scott Ross','Danielle Chaisson','Ethan Bell')--3

--delete any that snuck through
delete w from #work w
	where exists (select null from postNov26.rawSkills r where r.characterId=w.characterId and r.rawSkill=w.rawSkill)--0
delete w from #work w
	where exists (select null from postSep26.rawSkills r where r.characterId=w.characterId and r.rawSkill=w.rawSkill)--0
delete w from #work w
	where exists (select null from postJul26.rawSkills r where r.characterId=w.characterId and r.rawSkill=w.rawSkill)--0
delete w from #work w
	where exists (select null from postMay26.rawSkills r where r.characterId=w.characterId and r.rawSkill=w.rawSkill)--0
delete w from #work w
	where exists (select null from postApr26.rawSkills r where r.characterId=w.characterId and r.rawSkill=w.rawSkill)--0
delete w from #work w
	where exists (select null from postFeb26.rawSkills r where r.characterId=w.characterId and r.rawSkill=w.rawSkill)--0
delete w from #work w
	where exists (select null from postJan26.rawSkills r where r.characterId=w.characterId and r.rawSkill=w.rawSkill)--0

--smell test 5
select top 5 characterId,convert(varchar(50),playerName) playerName,convert(varchar(50),cleanLore) cleanLore
	--,convert(varchar(50),(select string_agg(spendReason, ', ') from anchorChangeLog a where w.playerName=a.playerName and a.eventType='S' and a.eventName='Event 88 January 2026')) spendReasons
	from #work w
	order by newid()

/*
characterId playerName                                         cleanLore
----------- -------------------------------------------------- --------------------------------------------------
84DXR       Kate Warburton                                     R. Lore: Aethermancy
74N5R       Ari Brisco Schofield                               R. Lore: Mountain Meets the Sky
7VNQJ       Hannah Butler                                      R. Lore: Planes
8AR46       Ryan Leonard                                       R. Lore: School of Suffering
74DDY       Adriana Griot                                      R. Lore: Planes

*/






select * from #work


--make sure spendReason is clean
drop table if exists #spendReasons
select distinct spendReason into #spendReasons from anchorchangeLog where eventType='S'
select * from #work w where not exists (select null from #spendReasons s where replace(w.cleanLore,'R. Lore: ','')=s.spendReason)--5, but for new lores (MMTS, Planes, trade)


--check for already entered
select playerName,null email,getdate() as timestamp,'S' eventType,'Event 95 December 2026' eventName
	, replace(w.cleanLore,'R. Lore: ','') spendReason
	--,-1 pointChange,'merged 20260325' sourceFile
	, characterId
		from #work w
		where exists (select null from anchorChangeLog a where a.playerName=w.playerName and a.eventType='S' and a.spendReason=replace(w.cleanLore,'R. Lore: ',''))--0


		select top 100 * from anchorChangeLog where characterId='74N5R'--got Mountain Meets the Sky in nov


insert into anchorChangeLog (playerName,email,timestamp,eventType,eventName,spendReason,pointChange,sourceFile,characterId)
	select playerName,null email,getdate() as timestamp,'S' eventType,'Event 95 December 2026' eventName
	, replace(w.cleanLore,'R. Lore: ','') spendReason
	,-1 pointChange,'manual 20261231' sourceFile, characterId
		from #work w
		where not exists (select null from anchorChangeLog a where a.playerName=w.playerName and a.eventType='S' and a.spendReason=replace(w.cleanLore,'R. Lore: ',''))--17


exec buildAnchorPointSheet--probably has to run in another window with 

select * from anchorChangeLog where characterId='8NAZ6'
delete anchorChangeLog where id=3328
