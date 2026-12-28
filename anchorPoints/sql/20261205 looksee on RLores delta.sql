use tm

--[1] determine the r. lores I'm looking for
drop table if exists #rLores
create table #rLores (lore varchar(255) not null primary key clustered
	,cleanLore varchar(255) null
	)
insert into #rLores 
select distinct rawSkill,dbo.cleanRawLore(rawSkill) from rawSkills
	where rawSkill like  'r%lore%'
		


--select * from #rLores order by 1--inspected, they are all there, but what a mess
update #rlores set cleanLore=replace(cleanLore,'R Lore','R. Lore')
update #rlores set cleanLore=replace(cleanLore,'R.Lore','R. Lore')
update #rlores set cleanLore=replace(cleanLore,'Lore','R. Lore') where cleanLore like 'Lore:%'
select distinct cleanLore from #rLores--382

drop table if exists #thisBuildEvent
;with cte as (select * from rawEvents where eventName like '%event 94%')
	,cte2 as (select *,dbo.cleanRawEventName(e.eventName,e.eventDate) cleanEventName from cte e)
	select c.* into #thisBuildEvent 
		from cte2 c
		join rawCPData cp on cp.characterId=c.characterId
		where cleanEventName='Event 94 November 2026'--673 this time -- which smells right from the analysis

		--#thisBuild where characterId='/'
drop table if exists #thisBuild
select distinct s.characterName,s.playerName,s.rawSkill,r.cleanLore,e.characterId
	into #thisBuild 
	from rawSkills s join #thisBuildEvent e on s.characterId=e.characterId
		join #rLores r on r.lore=s.rawSkill
--475


drop table if exists #lastBuild
select distinct s.characterName,s.playerName,s.rawSkill,r.cleanLore,c.characterId
	into #lastBuild 
	from postSep26.rawSkills s 
		join postSep26.rawCPdata c on c.characterId=s.characterId
		join #rLores r on r.lore=s.rawSkill
--692

--this query shows the difference (so far in load)
drop table if exists #work
select *
	into #work
	from #thisBuild t
	where not exists (select null from #lastBuild l where l.characterId=t.characterId and l.cleanLore=t.cleanLore)
	order by 2
	--504

select * from #work order by cleanLore
