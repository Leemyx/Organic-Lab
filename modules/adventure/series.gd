extends RefCounted

const DAYS=[1,10,50,100,300,500,1000]
const COLORS=["ff673e","ea386e","a543df","316ff0","00a8a4","e89612","5a43dc"]
const TITLES=["Prima scânteie","Flacără de rubin","Foc de ametist","Flacără de safir","Auroră verde","Foc solar","Flacără cosmică"]

# Use local civil dates, not elapsed seconds since a play session.
static func ordinal(date):
	return int(Time.get_unix_time_from_datetime_string(date+"T00:00:00")/86400.0)

static func status(data,today,hour):
	var last=data.get("daily","")
	var gap=ordinal(today)-ordinal(last) if last!="" else 2
	var previous=data.get("streak",1 if last!="" else 0)
	var count=previous if gap<=1 else 0
	return {count=count,best=maxi(previous,data.get("longest",0)),done=gap==0,late=gap==1 and count>0 and hour>=18,gap=gap}

static func credit(data,today,branch):
	var before=status(data,today,0)
	if before.gap<0: return false
	if before.gap!=0:
		data.streak=before.count+1
		data.longest=maxi(before.best,data.streak)
		data.daily=today
		data.daily_branches=[]
	if not data.has("daily_branches"): data.daily_branches=[]
	if branch not in data.daily_branches: data.daily_branches.append(branch)
	if data.daily_branches.size()==2: data.dual_day=true
	return before.gap!=0

static func rank_for(count):
	var rank=0
	for i in DAYS.size():
		if count>=DAYS[i]: rank=i
	return rank

static func phrase(count):
	return "1 zi" if count==1 else "%d de zile"%count if count%100==0 or count%100>=20 else "%d zile"%count

static func caption(state):
	if state.late: return "Mai ai timp până la miezul nopții\nSeria ta · "+phrase(state.count)
	if state.done: return "Seria de azi e aprinsă · "+phrase(state.count)+"\nRejoacă provocarea"
	return "Provocarea zilei\n"+("Aprinde flacăra" if state.count==0 else "Continuă seria · "+phrase(state.count))
