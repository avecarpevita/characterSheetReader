use tm
go
create or alter function cleanRawLore (@rawLore nvarchar(100))
returns nvarchar(100)
as
begin
declare @retval nvarchar(100)
select @retval=@rawLore
--double spaces, *, quotes, "restricted lore" normalized to R. Lore

set @retval=replace(@retval,'R.Lore','R. Lore: ')

set @retval=replace(@retval,'"','')
set @retval=replace(@retval,'''','')
set @retval=replace(@retval,'*','')
set @retval=replace(@retval,'restricted','R.')
while @retval like '%  %'
	select @retval=replace(@retval,'  ',' ') 
while @retval like '% :'
	set @retval=replace(@retval,' :',':')

	
set @retval=replace(@retval,'lore','Lore: ')
while @retval like '%: :%' 
	select @retval=replace(@retval,': :',':')

while @retval like '%::%' 
	select @retval=replace(@retval,'::',':')
--must be ': ' after lore
set @retval=stuff(@retval,patindex('%:%',@retval), 2,': ')
while @retval like '%  %'
	select @retval=replace(@retval,'  ',' ') 




	
--remove anything with "POK Lore"
if @retval like '%POK%Lore%' set @retval=null

--handle the (restricted lores and REALLY clean them up)

if @retval like '%assass%' set @retVal='R. Lore: The Assassin''s Arts'
if @retval like '%Blood Som%' set @retVal='R. Lore: Blood Sommelier'
if @retval like '%litho%y%' set @retVal='R. Lore: Lithoturgy'
if @retval like '%Magic%Theory%' set @retVal='R. Lore: Magical Theory'
if @retval like '%mount%sky%' set @retVal='R. Lore: Mountain Meets the Sky'
if @retval like '%MMTS%' set @retVal='R. Lore: Mountain Meets the Sky'
if @retval like '%mt%sky%' set @retVal='R. Lore: Mountain Meets the Sky'
--R. Lore: Mtn Meets the Sky
if @retval like '%Mtn%sky%' set @retVal='R. Lore: Mountain Meets the Sky'
if @retval like '%Sewer%' set @retVal='R. Lore: Catacombs'
if @retval like '%treat%meth%' set @retVal='R. Lore: Treatise Methodologies'
--R. Lore: Lucentergy
if @retval like '%Lucen%' set @retVal='R. Lore: Lucenturgy'

if @retval like '%6%Drag%' set @retVal='R. Lore: Six Dragons'
if @retval like '%War%Ten%' set @retVal='R. Lore: WOTC'

--R. Lore: Geography (Caverns of Tear)
if @retval like '%Geog%cav%tear%' set @retVal='R. Lore: Geography (Caverns of Tear)'
--R. Lore: Geography of Tear
if @retval like '%Geog%tear%' and @retval not like '%cav%' set @retVal='R. Lore: Geography of Tear'
--R. Lore: Theddesparri History
if @retval like '%thedd%hist%'  set @retVal='R. Lore: Theddesparri History'




return ltrim(rtrim(@retval))
end
/*

cleanRawLore

*/