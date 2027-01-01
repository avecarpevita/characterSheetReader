use tm

--[1] load the existing master sheet 
	--[https://docs.google.com/spreadsheets/d/1k7nJRc1OglY8B7dkddJlQeOo4hPL7Dq1Cp-ItnEREWI/edit?gid=0#gid=0]


drop table if exists #master
create table #master (
	characterId char(5) not null
	,realName varchar(255) not null
	,characterName varchar(255) not null
	,style varchar(25) not null
	,practiceCount int not null
	,gameDetail varchar(4000) not null
	
)
alter table #master add primary key clustered(realName,characterName,style)
bulk insert #master from 'C:\characterSheetReader\fightingStyles\masterSnapshot20261231.tsv' with(datafiletype='char',firstrow=4)

--make sure I see row 4
select top 100 * from #master where realName like 'aaron roth%'
--get count and smell
select count(*) from #master--412 is correct
select * from #master order by realName

--[2] load the practices (ALL) to determine adds to the master sheet
	--[https://docs.google.com/spreadsheets/d/1FxgqIz7hJurOsCmJZxlErhGXhJyjURI_vAPQmOTZikM/edit?gid=1242376946#gid=1242376946]
	--export as .tsv
	--edit in notepad and add a CRLF
	
drop table if exists #newPractices
create table #newPractices (
	[timestamp] datetime not null
	,email varchar(255) not null
	,realName varchar(255) not null
	,characterName varchar(255) not null
	,game varchar(255) not null
	,style varchar(255) not null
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
	,participant21 varchar(1000) not null
	,participant22 varchar(1000) not null
	,participant23 varchar(1000) not null
	,participant24 varchar(1000) not null
	,participant25 varchar(1000) not null
	,participant26 varchar(1000) not null
	,participant27 varchar(1000) not null
	,participant28 varchar(1000) not null
	,participant29 varchar(1000) not null
	,participant30 varchar(1000) not null
	)
alter table #newPractices add primary key clustered(game,style,realName,practicewhen)
bulk insert #newPractices from 'C:\characterSheetReader\fightingStyles\practicesSnapshot20261231.tsv' with(datafiletype='char',firstrow=2)--9

select * from #newPractices order by try_cast(timestamp as datetime) desc--69 is correct
--select top 100 * from #newPractices where game='May 2026'

--manual fix
update n
	set n.participant14='8ZVN4    Kenji Zhu-Lung- Mike Morales    '
	from #newPractices n where timestamp='2026-05-06 20:56:56.000'

--EYEBALL THEM HERE FOR LESS THAN 10!!!
--EYEBALL THEM HERE FOR LESS THAN 10!!!
--EYEBALL THEM HERE FOR LESS THAN 10!!!
--EYEBALL THEM HERE FOR LESS THAN 10!!!
--EYEBALL THEM HERE FOR LESS THAN 10!!!

--[3]--note the max cutoff from #practicesToDate for future use
select * from #newPractices order by [timestamp] desc--2026-08-25 21:13:16.000

--[4]--delete previous practices, and practices that did not complete oocRules
select distinct oocRules from #newPractices--everybody is gucci

select top 100 * from #newPractices where oocRules<>'Charging -- including charging between gaps. (pg. 352), Use of the Caution keyword. (pg. 339), The Flurry Rule. (pg. 350), Parry, Dodge, Willpower, Magic Resist, and Physical Resist. (pg. 335), Roleplaying your damage and acknowledging successful attacks (pg. 325)'

--[5]--explode #newPractices
drop table if exists #newPracticesExploded
;with cte as (
select game,style,participant01 as participant	from #newPractices
union select game,style,participant02 as participant	from #newPractices
union select game,style,participant03 as participant	from #newPractices
union select game,style,participant04 as participant	from #newPractices
union select game,style,participant05 as participant	from #newPractices
union select game,style,participant06 as participant	from #newPractices
union select game,style,participant07 as participant	from #newPractices
union select game,style,participant08 as participant	from #newPractices
union select game,style,participant09 as participant	from #newPractices
union select game,style,participant10 as participant	from #newPractices
union select game,style,participant11 as participant	from #newPractices
union select game,style,participant12 as participant	from #newPractices
union select game,style,participant13 as participant	from #newPractices
union select game,style,participant14 as participant	from #newPractices
union select game,style,participant15 as participant	from #newPractices
union select game,style,participant16 as participant	from #newPractices
union select game,style,participant17 as participant	from #newPractices
union select game,style,participant18 as participant	from #newPractices
union select game,style,participant19 as participant	from #newPractices
union select game,style,participant20 as participant	from #newPractices
union select game,style,participant21 as participant	from #newPractices
union select game,style,participant22 as participant	from #newPractices
union select game,style,participant23 as participant	from #newPractices
union select game,style,participant24 as participant	from #newPractices
union select game,style,participant25 as participant	from #newPractices
union select game,style,participant26 as participant	from #newPractices
union select game,style,participant27 as participant	from #newPractices
union select game,style,participant28 as participant	from #newPractices
union select game,style,participant29 as participant	from #newPractices
union select game,style,participant30 as participant	from #newPractices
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

update #newPracticesExploded set nameInfoRaw=ltrim(rtrim(nameInfoRaw))
update #newPracticesExploded set characterId='8E4XE' where nameInfoRaw='- The Persevering Hope - Nicholas Marles'
update #newPracticesExploded set characterId='8KGEM' where nameInfoRaw='- Tanek Swanf - Jason Jahromi'
update #newPracticesExploded set characterId='7J5ZW' where nameInfoRaw='- Zar''gest - Michel Wong'
update #newPracticesExploded set characterId='86DEJ' where nameInfoRaw='- Ko''Vally - Robert Valdez'
update #newPracticesExploded set characterId='8KGEM' where nameInfoRaw='- Tanek Swavf - Jason Jahromi'
update #newPracticesExploded set characterId='85QYA' where nameInfoRaw='Katalyna Valentyyna - Ash Casanova'
update #newPracticesExploded set characterId='8MG4R' where nameInfoRaw='Laekmir Kottr - Pavana Somisetty'

update #newPracticesExploded set characterId='7XXEV' where nameInfoRaw='- Tanek Swanf - Jason Jahromi'
update #newPracticesExploded set characterId='7XXEV' where nameInfoRaw='- Tanek Swavf - Jason Jahromi'
update #newPracticesExploded set characterId='8MG4R' where nameInfoRaw='Laekmir Kottr - Pavana Somisetty'

update #newPracticesExploded set characterId='8MG4R' where nameInfoRaw in ('Laekmir Kottr - Pavana Somisetty','Laekmir Kottr - Pavana Somisetty','Laekmir Kottr - Pavana Somisetty','Laekmir Kottr - Pavana Somisetty')
update #newPracticesExploded set characterId='7DZ9B' where nameInfoRaw='/ Syrendra / Ash Luna'
update #newPracticesExploded set characterId='8M9NJ' where nameInfoRaw='/ Skullmaggot / Andrew Frejek'
update #newPracticesExploded set characterId='8QY6J' where nameInfoRaw='/ Cassius Fynch / Jackson Korsgaard'

update #newPracticesExploded set characterId='859ND' where nameInfoRaw in ('Luminitous GÇô Devin McCarthy','Luminintous - Devin McCarthy')

update #newPracticesExploded set characterId='8VGDD' where nameInfoRaw='Desmond Jollicouer- Samuel Lock'
update #newPracticesExploded set characterId='7AQDN' where nameInfoRaw='Strikarn Orson - Brian Williams'

update #newPracticesExploded set characterId='8GGRM' where nameInfoRaw='Nalain Calae - Rose Kochanek'

update #newPracticesExploded set characterId='7GZAN' where nameInfoRaw='Sahar Daxsharia - Lily Thiemens'

update #newPracticesExploded set characterId='8MG4R' where nameInfoRaw='Laekmir Kottr - Pavana Somisetty'
update #newPracticesExploded set characterId='8XNXE' where nameInfoRaw='Deacon Ariadne- William Conti'

update #newPracticesExploded set characterId='8XNXE' where nameInfoRaw like '%Quincy%Trevor Ryan%'
update #newPracticesExploded set characterId='8RZNQ' where nameInfoRaw like '%Thorkell%Franklin%'
update #newPracticesExploded set characterId='8RZNQ' where nameInfoRaw like '%Thorkell%Franklin%'
update #newPracticesExploded set characterId='85QYA' where nameInfoRaw like '%Katalyna%Casanova%'
update #newPracticesExploded set characterId='8PQWR' where nameInfoRaw like '%Villalobos%Alvarez%'

update n
	set n.characterId=upper(n.characterId)
		,n.nameInfoRaw=ltrim(rtrim(n.nameInfoRaw))
		,n.characterName=r.characterName
		,n.playerName=r.playerName
	from #newPracticesExploded n
		 join postNov26.rawCPData r on r.characterId=n.characterId
		where n.playerName is null

update n
	set n.characterId=upper(n.characterId)
		,n.nameInfoRaw=ltrim(rtrim(n.nameInfoRaw))
		,n.characterName=r.characterName
		,n.playerName=r.playerName
	from #newPracticesExploded n
		 join postSep26.rawCPData r on r.characterId=n.characterId
		where n.playerName is null

update n
	set n.characterId=upper(n.characterId)
		,n.nameInfoRaw=ltrim(rtrim(n.nameInfoRaw))
		,n.characterName=r.characterName
		,n.playerName=r.playerName
	from #newPracticesExploded n
		 join postJul26.rawCPData r on r.characterId=n.characterId
		where n.playerName is null

update n
	set n.characterId=upper(n.characterId)
		,n.nameInfoRaw=ltrim(rtrim(n.nameInfoRaw))
		,n.characterName=r.characterName
		,n.playerName=r.playerName
	from #newPracticesExploded n
		join postMay26.rawCPData r on r.characterId=n.characterId
		where n.playerName is null

update n
	set n.characterId=upper(n.characterId)
		,n.nameInfoRaw=ltrim(rtrim(n.nameInfoRaw))
		,n.characterName=r.characterName
		,n.playerName=r.playerName
	from #newPracticesExploded n
		 join postApr26.rawCPData r on r.characterId=n.characterId
		where n.playerName is null

update n
	set n.characterId=upper(n.characterId)
		,n.nameInfoRaw=ltrim(rtrim(n.nameInfoRaw))
		,n.characterName=r.characterName
		,n.playerName=r.playerName
	from #newPracticesExploded n
		 join postFeb26.rawCPData r on r.characterId=n.characterId
		where n.playerName is null
update n
	set n.characterId=upper(n.characterId)
		,n.nameInfoRaw=ltrim(rtrim(n.nameInfoRaw))
		,n.characterName=r.characterName
		,n.playerName=r.playerName
	from #newPracticesExploded n
		 join rawCPData r on r.characterId=n.characterId
		--rawCPData where characterId='8MG4R'

--these are whitelisted for now
delete #newPracticesExploded where nameInfoRaw in (
'- Fletch - Mossuill'
,'- Grrjikkle - Adam Reyes'
,'Benedikta- Brittany Balcom'
,'Grjikkle - Adam Reyes'
,'Irwin Stormion - Sean Williams'
,'No ID #- Taijas Khatar Ancarus- Travis Shaw'
,'Vesper - Al Amiren')

--fix script
select distinct 'update #newPracticesExploded set characterId=''taco'' where nameInfoRaw='''+nameInfoRaw+'''',*  from #newPracticesExploded where characterName is null--4

delete #newPracticesExploded where playerName is null
		
	

--[5]--explode #master
drop table if exists #masterExploded
select m.*
	,ltrim(rtrim(x.[value])) as game
	into #masterExploded
	from #master m
		cross apply string_split(m.gameDetail,',') x
create unique clustered index x on #masterExploded(game,style,characterId)
--#masterExploded where realName is null

--[6]--combine #newPracticesExploded and #masterExploded
drop table if exists #revisedMasterExploded
select characterId,game,style 
	into #revisedMasterExploded
	from #newPracticesExploded
union select characterId,game,style from #masterExploded
create unique clustered index x on #revisedMasterExploded(game,style,characterId)
--#revisedMasterExploded where realName is null

--[7]--rollup into #newMaster
drop table if exists #newMaster
select r.characterId	
	,min(c.playerName) realName
	,min(c.characterName) characterName
	,r.style
	,count(*) practiceCount
	,string_agg(game,', ') gameDetail
	into #newMaster
	from #revisedMasterExploded r
		left join rawCpData c on c.characterId=r.characterId
	group by r.characterId,r.style
	order by 2,4

--[8]--dump this into the master (after backing up the master)
delete #newMaster where realname is null
select * from #newMaster order by realName,characterName


/*
R. Lore - The Assassin's Arts
Short Weapons, Thrown Weapons and Bow and Arrow
	or Effendal Weapon Mastery in lieu of these three skills
			Stealth Attack
			Disguise or Glamour

Journeyman 
	At least 20 additional cp in skills from The Assassin's Arts or Skullduggery sections. The initial 6 CP for Stealth Attack and 4 CP for Disguise are not counted towards this total.


*/

drop table if exists #check
select n.characterId
	,convert(char(35),n.realName) realName
	,convert(char(35),n.characterName) characterName
	,string_agg(case when rawSkill like '%lore%assass%' then rawSkill 
		when rawSkill like '%thrown%' then rawSkill
		when rawSkill like '%short%' then rawSkill
		when rawSkill like '%bow%' then rawSkill
		when rawSkill like '%weapon mast%' then rawSkill
		when rawSkill like '%Stealth%' then rawSkill
		when rawSkill like '%Disguise%' then rawSkill
		when rawSkill like '%Glamour%' then rawSkill
		when rawSkill like '%Oversized%' and try_cast(rawCPSpent as int)=8 then rawSkill+' at 8'
		when rawSkill like '%two%handed%' and try_cast(rawCPSpent as int)=6 then rawSkill+' at 6'
		when rawSkill like '%one%handed%' and try_cast(rawCPSpent as int)=3 then rawSkill+' at 3'

		end,' | ') skills
		,min(practiceCount) practiceCount
	into #check
	from #newMaster n 
	join rawSkills r on r.characterId=n.characterId
	where n.practiceCount>=3 and n.style like '%ass%' 
	group by n.characterId,n.realName,n.characterName
	order by 3

select * from #check
	where skills not like '%lore%ass%'
	or (skills not like '%Disguise%' and skills not like '%Glamour%')
	or (skills not like '%Stealth%' )
	or (skills not like '%thrown%' and skills not like '%weapon mast%')
	or (skills not like '%short%' and skills not like '%weapon mast%' and skills not like '%Oversized%8%' and skills not like '%two%handed%6%' and skills not like '%one%hand%3%')
	or (skills not like '%bow%' and skills not like '%weapon mast%')

7554G	Cass Coomber                       --sheet is a complete shit show, but missing the rLoreAss it is not
8GGRM	Rose Kochanek                     --missing stealth

delete #check
	where skills not like '%lore%ass%'
	or (skills not like '%Disguise%' and skills not like '%Glamour%')
	or (skills not like '%Stealth%' )
	or (skills not like '%thrown%' and skills not like '%weapon mast%')
	or (skills not like '%short%' and skills not like '%weapon mast%' and skills not like '%Oversized%8%' and skills not like '%two%handed%6%' and skills not like '%one%hand%3%')
	or (skills not like '%bow%' and skills not like '%weapon mast%')--2

#check where practiceCount>=6--now 5

drop table if exists #check2
select c.characterId,c.realName,c.characterName
	,string_agg(r.rawSkill,'|') rawSkills
	,sum(try_cast(rawCPSpent as int)) cpSpent
	,max(n.practiceCount) practicecount
	into #check2
	from #check c join #newMaster n on c.characterId=n.characterId
		join rawSkills r on r.characterId=c.characterId
	where n.practiceCount>=6 and n.style like '%ass%'
		and (r.rawSkill like '%10%dam%' 
							 or r.rawSkill like '%stud%kill%' 
							 or r.rawSkill like '%twist%knif%' 
							 or r.rawSkill like '%shin%kick%' 
							 or r.rawSkill like '%sand%eye%' 
							 or r.rawSkill like '%hid%weap%' 
							 or r.rawSkill like '%leap%'
							 or r.rawSkill like '%death%vault%' 
							 or r.rawSkill like '%rope%use%' 
							 
							 or r.rawSkill like '%master%disg%'  
							 or r.rawSkill like '%detect%disg%'  
							 or r.rawSkill like '%escape%'  
							 or r.rawSkill like '%pois%res%'  
							 or r.rawSkill like '%pois%imm%'  
							 or r.rawSkill like '%lockpick%'  
							 or r.rawSkill like '%gambl%'  
							 or r.rawSkill like '%torture%'  
							 
							 )
	group by c.characterId,c.realName,c.characterName



;with cte as (
select characterId,realName,characterName,'Master' rankQualified,practiceCount,cpSpent from #check2 where cpSpent>=40 and practiceCount>=9
union 
select characterId,realName,characterName,'Journeyman' rankQualified,practiceCount,cpSpent from #check2 o where cpSPent>=20 and practiceCount>=6
	and not exists (Select null from #check2 i where i.characterId=o.characterId and cpSpent>=40 and practiceCount>=9)
union
select characterId,realName,characterName,'Apprentice' rankQualified,practiceCount,0 cpSpent from #check c where not exists (select null from #check2 c2 where c2.characterId=c.characterId  and cpSPent>=20 )
)
select c.* 
	,r.email
	from cte c join rawCpData r on r.characterId=c.characterId
	order by rankQualified,characterName

/*
characterId realName                            characterName                       rankQualified practiceCount cpSpent     email
----------- ----------------------------------- ----------------------------------- ------------- ------------- ----------- ----------------------------------------------------------------------------------------------------
7946G       Akash Canjels                       Anairo Calae Valance                Apprentice    3             0           acanjels@gmail.com
7EQXJ       Chris Willett                       Boaz "Cipher" Azrielius             Apprentice    3             0           cpwillett@gmail.com
8XNXE       William Conti                       Deacon Ariadne                      Apprentice    3             0           Contiw8@gmail.com
8N6NE       Iris Do                             Doctor Amelya                       Apprentice    6             0           do.iris0101@gmail.com
7PQMW       Najva Sol                           Isabella Montaige                   Apprentice    3             0           Najvasol@gmail.com
7JG4P       Taylor Harrs                        Jaguar                              Apprentice    5             0           taylorharrs@gmail.com
8K4QA       Kit Wells                           Ke’wyn                              Apprentice    4             0           Kitswells@gmail.com
8NJ4K       Sebastian della Gatta               Omentos Ventavius                   Apprentice    3             0           seabassdg42@gmail.com
7EQ5W       Jordan Irby                         Rai’byn Beleron                     Apprentice    4             0           my_creative_mind@yahoo.com
84DY9       James O'Neil                        Rembrandt van Tweebloemen           Apprentice    3             0           adrain.case.ic@gmail.com
7554G       Cass Coomber                        Victory Wildsong                    Apprentice    5             0           cassandracoomber@gmail.com
7GA99       Brady Heaton                        Virgil Acula                        Apprentice    6             0           thelastknighterrant@gmail.com
8VMJP       Clint Worley                        Jack Martindale                     Journeyman    6             55          clint.l.worley@gmail.com
85GKA       Aurum Pallitto                      Junius                              Journeyman    6             20          pallittoxz@gmail.com
84DVJ       Gil Ramirez                         Salomon “Slip” Jasset               Journeyman    7             105         GilTheVlogsmith@gmail.com
*/

--Six Dragons
select * from #newMaster where practiceCount>=3 and style like '%Six Dragon%' order by 2--44 for now

/*
R. Lore - Six Dragons
			Two-Weapon Fighting
			Oversized Weapon Use or Weapon Master

journeyman
At least 20 cp from the General Combat Skills section.

apprentice
AT least 40 cp from the General Combat Skills section
*/


drop table if exists #check
select n.characterId
	,convert(char(35),n.realName) realName
	,convert(char(35),n.characterName) characterName
	,string_agg(case when rawSkill like '%Six%Dragon%' or rawSkill like '%6%Dragon%' then rawSkill 
		when rawSkill like '%Two%Weapon%Fighting%' then rawSkill
		when rawSkill like '%weapon mast%' then rawSkill
		when rawSkill like '%Oversized%' then rawSkill
		--when rawSkill like '%toughness%' then rawSkill
		--when rawSkill like '%dodge%' then rawSkill
		--when rawSkill like '%willpower%' then rawSkill
		--when rawSkill like '%parry%' then rawSkill
		--when rawSkill like '%guardian%' then rawSkill
		--when rawSkill like '%stamina train%' then rawSkill
		--when rawSkill like '%great stamina%' then rawSkill
		--when rawSkill like '%great strike%' then rawSkill
		--when rawSkill like '%tactical lunge%' then rawSkill
		--when rawSkill like '%stun%' then rawSkill
		end,' | ') skills
	,max(n.practiceCount) practiceCount
	into #check
	from #newMaster n 
	join rawSkills r on r.characterId=n.characterId
	where n.practiceCount>=3 and n.style like '%six dragon%'
	group by n.characterId,n.realName,n.characterName
	order by 3

select * from #check
	where (skills not like '%Six%Dragon%' and skills not like '%6%Dragon%')
	or (skills not like '%Two%Weapon%Fighting%')
	or (skills not like '%weapon mast%' and skills not like '%Oversized%')

delete #check
	where (skills not like '%Six%Dragon%' and skills not like '%6%Dragon%')
	or (skills not like '%Two%Weapon%Fighting%')
	or (skills not like '%weapon mast%' and skills not like '%Oversized%')--11



drop table if exists #check2
select c.characterId,c.realName,c.characterName
	,string_agg(r.rawSkill,'|') rawSkills
	,sum(try_cast(rawCPSpent as int)) cpSpent
	,max(n.practiceCount) practiceCount
	into #check2
	from #check c join #newMaster n on c.characterId=n.characterId
		join rawSkills r on r.characterId=c.characterId
	where n.practiceCount>=6 and n.style like '%six dragon%'
		and (r.rawSkill like '%toughness%' 
							 or r.rawSkill like '%dodge%' 
							 or r.rawSkill like '%willpower%' 
							 or r.rawSkill like '%parry%' 
							 or r.rawSkill like '%guardian%' 
							 or r.rawSkill like '%stamina train%' 
							 or r.rawSkill like '%great stamina%'
							 or r.rawSkill like '%great strike%' 
							 or r.rawSkill like '%tactical lunge%' 
							 or r.rawSkill like '%stun%'  )
	group by c.characterId,c.realName,c.characterName


;with cte as (
select characterId,realName,characterName,'Master' rankQualified,practiceCount,cpSpent from #check2 where cpSpent>=40 and practiceCount>=9
union 
select characterId,realName,characterName,'Journeyman' rankQualified,practiceCount,cpSpent from #check2 o where cpSPent>=20 and practiceCount>=6
	and not exists (Select null from #check2 i where i.characterId=o.characterId and cpSpent>=40 and practiceCount>=9)
union
select characterId,realName,characterName,'Apprentice' rankQualified,practiceCount,0 cpSpent from #check c where not exists (select null from #check2 c2 where c2.characterId=c.characterId  and cpSPent>=20 )
)
select c.* 
	,r.email
	from cte c join rawCpData r on r.characterId=c.characterId
	order by rankQualified,characterName

/*
characterId realName                            characterName                       rankQualified practiceCount cpSpent     email
----------- ----------------------------------- ----------------------------------- ------------- ------------- ----------- ----------------------------------------------------------------------------------------------------
8K49R       Justen Speratos                     Azymondias Zysyss                   Apprentice    7             0           justensperatos@gmail.com
74DWK       Lux Icarian                         Chimera                             Apprentice    6             0           Lux.Icarian@gmail.com
7W6V9       Cody Carmer                         Diathal Deadrix-Terminatus          Apprentice    3             0           carmercody@gmail.com
8QYQX       Micah Lamdin                        Kheldarin                           Apprentice    5             0           mlamdin@gmail.com
8EQJJ       Alexander Webber                    Krowe                               Apprentice    5             0           alexanderswebber@gmail.com
8QYG9       Melissa Melendez                    Major Zelmira Caranthand Velyrone N Apprentice    4             0           mthomas21522@gmail.com
7EDYM       Josh Bisquera                       Nimbus Tear                         Apprentice    5             0           joshbisquera12@gmail.com
8PQVW       Katt Jean                           Protector                           Apprentice    3             0           kattjean1@yahoo.com
8QV4A       Clint Duff                          Richard                             Apprentice    3             0           asoyatoe@gmail.com
8QJ4E       Adam Campbell-Kruger                Roland d'Argent                     Apprentice    3             0           adamcampbellkruger@gmail.com
7N6XZ       Justin Chan                         Ryx                                 Apprentice    4             0           justinct@hotmail.com
8EQG9       Nicholas Prouty                     Shadrek Dario                       Apprentice    5             0           1nicopico@gmail.com
7GA99       Brady Heaton                        Virgil Acula                        Apprentice    8             0           thelastknighterrant@gmail.com
8EDVE       Collin Babcock                      Audax                               Journeyman    6             99          pelordonotwant@gmail.com
8QY6J       Jackson Korsgaard                   Cassius Fynch                       Journeyman    7             28          jacksonkorsgaard@gmail.com
89W6P       Nick Williams                       Casútor                             Journeyman    7             143         nick@swingnick.com
8J6WX       Stephen McArthur                    Cecil                               Journeyman    8             137         scm2117@gmail.com
8AQKN       Max Pflueger                        Darius Dravik                       Journeyman    7             38          mpflueger@gmail.com
8VMJP       Clint Worley                        Jack Martindale                     Journeyman    7             53          clint.l.worley@gmail.com
7BKK6       TJ Reyes                            Jin Yumiya                          Journeyman    7             59          treyes86@gmail.com
8GZXE       Jerrod Hayes                        Kandóryn Pellintië                  Journeyman    8             39          zolomgaming@gmail.com
8W6AZ       Sebastian della Gatta               Kavu                                Journeyman    8             44          seb@mostlymustard.com
8BVRW       Russell Willoughby                  Sylver Sequoia                      Journeyman    11            32          rwilloughby77@gmail.com
7XZXK       Daniel West                         Val McAllister                      Journeyman    7             88          daniel.west739@gmail.com
8KA6D       Dylan Yanke                         Victor Frost                        Journeyman    8             29          yankedylan@gmail.com
7PPDX       Albert Blattler                     Gwillion Silduine, the Cross-Eyed T Master        10            41          ablattle1@gmail.com
76GGG       Jonathan Young                      Jarin'ael Aethyn                    Master        10            67          jonathanyoungmusic@gmail.com
8ZVN4       Mike Morales                        Kenji Zhu-Lung                      Master        10            130         kenji_247@hotmail.com
74KVG       Brian Kibler                        Khar'tan                            Master        10            106         bmkibler@gmail.com
84DVJ       Gil Ramirez                         Salomon “Slip” Jasset               Master        9             83          GilTheVlogsmith@gmail.com
8M9NJ       Andrew Frejek                       Skull Maggot                        Master        10            120         andrewtfrejek@gmail.com
7DZ9B       Ash Luna                            Syrendra Northwode                  Master        11            56          wulfriick@gmail.com
8A6NQ       Caleb Medchill                      Zeffladin Keareth                   Master        10            68          caleb.medchill@gmail.com
*/




drop table if exists #check
select n.characterId
	,convert(char(35),n.realName) realName
	,convert(char(35),n.characterName) characterName
	,string_agg(case when rawSkill like '%suffer%'  then rawSkill 
		when rawSkill like '%Forearm%' then rawSkill
		when rawSkill like '%Shin%' then rawSkill
		
		end,' | ') skills
	,max(n.practiceCount) practiceCount
	into #check
	from #newMaster n 
	join rawSkills r on r.characterId=n.characterId
	where n.practiceCount>=3 and n.style like '%suffer%' 
	group by n.characterId,n.realName,n.characterName
	order by 3

select * from #check where (skills not like '%suffer%' )--5
delete from #check where (skills not like '%suffer%' )--5

select * from #check where (skills not like '%Forearm%' )
	or (skills not like '%Shin%')--0



drop table if exists #check2
select c.characterId,c.realName,c.characterName
	,string_agg(r.rawSkill,'|') rawSkills
	,sum(try_cast(rawCPSpent as int)) cpSpent
	,max(n.practiceCount) practiceCount
	into #check2
	from #check c join #newMaster n on c.characterId=n.characterId
		join rawSkills r on r.characterId=c.characterId
	where n.practiceCount>=6 and n.style like '%suffer%'
		and (r.rawSkill like '%slow%bleed%' 
							 or r.rawSkill like '%medi%still%' 
							 or r.rawSkill like '%slow%death%' 
							 or r.rawSkill like '%tort%resist%' 
							 or r.rawSkill like '%tort%immu%' 
							 or r.rawSkill like '%toughness%' 
							 or r.rawSkill like '%dodge%' 
							 or r.rawSkill like '%willpower%' 
							 or r.rawSkill like '%parry%' 
							 or r.rawSkill like '%guardian%' 
							 or r.rawSkill like '%stamina train%' 
							 or r.rawSkill like '%great stamina%'
							 or r.rawSkill like '%great strike%' 
							 or r.rawSkill like '%tactical lunge%' 
							 or r.rawSkill like '%stun%'
							 
							 or r.rawSkill like '%stealth%' 
							 or r.rawSkill like '%10%damage%'
							 or r.rawSkill like '%stud%kill%' 
							 or r.rawSkill like '%twist%kni%' 
							 or r.rawSkill like '%shin%kick%'
							 or r.rawSkill like '%hidd%weap%'
							 or r.rawSkill like '%leap%'
							 or r.rawSkill like '%death%vault%'
							 or r.rawSkill like '%rope%use%')

	group by c.characterId,c.realName,c.characterName



;with cte as (
select characterId,realName,characterName,'Master' rankQualified,practiceCount,cpSpent from #check2 where cpSpent>=40 and practiceCount>=9
union 
select characterId,realName,characterName,'Journeyman' rankQualified,practiceCount,cpSpent from #check2 o where cpSPent>=20 and practiceCount>=6
	and not exists (Select null from #check2 i where i.characterId=o.characterId and cpSpent>=40 and practiceCount>=9)
union
select characterId,realName,characterName,'Apprentice' rankQualified,practiceCount,0 cpSpent from #check c where not exists (select null from #check2 c2 where c2.characterId=c.characterId  and cpSPent>=20 )
)
select c.* 
	,r.email
	from cte c join rawCpData r on r.characterId=c.characterId
	order by rankQualified,characterName