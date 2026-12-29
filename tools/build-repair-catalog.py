"""Generate the live repair subset from the ordered AME playbook (PyYAML).
Run from CuteOS repo root: python tools/build-repair-catalog.py
No commands, deleted keys, services/drivers outside the allowlist, or app removals.
"""
import json, re, pathlib, yaml, collections
ROOT=pathlib.Path(__file__).resolve().parents[1]
def actions(path):
    return yaml.compose(path.read_text(encoding="utf-8-sig")).value[0][1].value
def obj(node):
    return {k.value: v.value if isinstance(v,yaml.ScalarNode) else [x.value for x in v.value] for k,v in node.value}
def norm(p):
    p=re.sub(r'^HKEY_LOCAL_MACHINE\\',r'HKLM\\',p,flags=re.I)
    p=re.sub(r'^HKEY_CURRENT_USER\\',r'HKCU\\',p,flags=re.I)
    return p
# Explicitly reviewed nonessential service names (no driver Start values, update/security,
# network, diagnostics, backup, printing, authentication, virtualization or shared services).
SERVICES=set('sysmain themes Beep MapsBroker wisvc diagtrack NvTelemetryContainer RetailDemo BcastDVRUserService PushToInstall WalletService WMPNetworkSvc AJRouter AppVClient MixedRealityOpenXRSvc'.lower().split())
TASKS=re.compile(r'\\(Feedback\\Siuf|Customer Experience Improvement Program|Application Experience\\(?:AitAgent|Microsoft Compatibility Appraiser|ProgramDataUpdater)|Sustainability\\SustainabilityTelemetry|PerfTrack\\BackgroundConfigSurveyor|Windows Error Reporting\\QueueReporting|Maps\\Maps(?:ToastTask|UpdateTask)|RetailDemo\\|Retail Demo\\|OfficeTelemetryAgent|PI\\Sqm-Tasks|Server Manager\\CloudUsageMetrics)',re.I)
STAGES={'06-performance.yml','08-tweaks.yml','09-privacy.yml','10-explorer.yml','11-system.yml','20-tweaks.yml','21-gpu.yml','22-extra-privacy.yml','25-checklist.yml','13-network.yml'}
# Scope to standalone registry settings, not shell registration, permissions, update/security
# policies, on-disk logging, service startup values, enrollment or accessibility settings.
ALLOW=re.compile(r'^(?:HKLM\\SYSTEM\\CurrentControlSet\\Control\\(?:PriorityControl|Power(?:\\[^\\]+)*|Session Manager\\(?:kernel|Executive|Memory Management|I/O System|Power|Configuration Manager|Environment)|Wdf|usbflags|Storage|FileSystem|Classpnp|GraphicsDrivers(?:\\Scheduler)?)(?:$)|HKLM\\SYSTEM\\CurrentControlSet\\Services\\(?:NDIS\\Parameters|stornvme\\Parameters\\Device|BrokerInfrastructure\\Parameters|USB(?:HUB3)?(?:\\Parameters)?|usbhub|usbccgp\\Parameters|Tcpip6?\\Parameters)$|HKLM\\SOFTWARE\\Microsoft\\Windows NT\\CurrentVersion\\(?:Multimedia\\SystemProfile|Windows(?:\\Input\\DelayZonePalmRejection)?|Image File Execution Options\\[^\\]+\\PerfOptions)$|HKLM\\SOFTWARE\\Microsoft\\(?:Input(?:\\.*)?|Windows\\Dwm)$|HKLM\\(?:SOFTWARE\\NVIDIA Corporation\\.*|SYSTEM\\CurrentControlSet\\Services\\nvlddmkm(?:\\.*)?)$|HK(?:LM|CU)\\SOFTWARE\\(?:Policies\\Microsoft\\(?:Windows\\(?:CloudContent|DataCollection|AdvertisingInfo|GameDVR|WindowsAI|WindowsCopilot|Windows Search|AppCompat|Explorer|InputPersonalization|SettingSync|HandwritingErrorReports|Maps|TabletPC)|InputPersonalization|WindowsInkWorkspace|Office\\16\.0\\OSM\\.*|SQMClient\\Windows|Dsh)|Policies\\WindowsNotepad)(?:$)|HK(?:LM|CU)\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\(?:ContentDeliveryManager|AdvertisingInfo|Privacy|GameDVR|Explorer\\(?:Advanced|BamThrottling|Serialize)|Search|Policies\\DataCollection|SettingSync(?:\\.*)?|CrossDeviceResume\\Configuration|SystemSettings\\AccountNotifications)$|HKCU\\(?:System\\GameConfigStore|SOFTWARE\\Microsoft\\(?:GameBar|DirectX\\UserGpuPreferences|Input(?:\\Settings|\\TIPC)?|InputPersonalization(?:\\TrainedDataStore)?|TabletTip\\1\.7|Siuf\\Rules)|Software\\Valve\\Steam|Control Panel\\(?:Mouse|Keyboard|Desktop))$)',re.I)
# More conservative than installation: never reapply diagnostics suppression, watchdog,
# security mitigation, boot/power-state/platform overrides, device-disable or visual customization.
DENY=re.compile(r'watchdog|bugcheck|crashdump|logsdisabled|disable.*counter|preemption|class1initialunpark|forcesparking|forceparking|cacheawarescheduling|enableminimalhiber|hiberfile|hibernate|hiberboot|msdisabled|storageD3|disable.*volsnap|ntfsdisable8dot3|disable.*lpm|disableselectivesuspend|miracast|disable.*runtimepower|mitigation|audit|logging|logerror|logwarning|telemetryerror|disablewpbt|disableexception|disablecontrolflow|featuresettings|selfhealing|virtualization|skiphibernatememory|platformaoac|platformrole|ignorecs|disableinboxpep|disableidlestates|disable.*throttling|disablestorage|disable.*preemption|tdr|dma.?remap|disablewdi|disable.*watchdog|disabledcomponents|disableipv6|allowinsecure|alwaysinstallelevated|disableencryption|disable.*security|enable.*security|disable.*password|disable.*recovery|disable.*diagnostic|disablepagingexecutive|disablepagecombining|nvmedisableperf|d3cold|disablegpu|logpixels|win8dpiscaling|userpreferencesmask|wallpaper|accent|taskbar|startmenu|startlayout|desktoptheme|personalization|mouse(wheelrouting|sensitivity|trails|speed)|doubleclick|initialkeyboard|keyboard(delay|speed)|foregroundlock|autoendtasks|waittokill|hungapp|rawmouse|palmrejection|inputserviceenabled|disable.*language|disable.*font|allowcloudsearch|disable.*indexing|disable.*thumb|disable.*onedrive|disable.*appcompatengine|disableengine|disablepca|disableuar|disable.*logging|disablesysfx|disable.*lockscreen|disable.*location|disable.*sensors|disable.*touch|disable.*input|enableinputsuppression|mousehover|compatibleasstable|hwsch treatexperimental|hwschtreatexperimental|overlaytestmode|disable.*writecombining|enable.*preemption',re.I)
# Only registry default values from approved sources; later playbook entries win.
last={}; skip=collections.Counter()
for stage in actions(ROOT/'Configuration/custom.yml'):
    path=ROOT/'Configuration'/obj(stage)['path'].replace('\\','/')
    for a in actions(path):
        r=obj(a) if isinstance(a,yaml.MappingNode) else {}
        typ=a.tag.rstrip(':')
        source=path.relative_to(ROOT).as_posix()
        if typ=='!registryValue':
            p=norm(r['path']); name=r.get('value',''); key=('registry',p.lower(),name.lower())
            row={'kind':'registry','path':p,'name':name,'type':r.get('type','none'),'data':r.get('data',''),'operation':r.get('operation','set'),'source':source}
            if 'builds' in r: row['builds']=r['builds']
            if 'option' in r: reason='installer option'
            elif path.name not in STAGES or not ALLOW.search(p) or DENY.search(name): reason='excluded scope'
            elif row['operation'] not in ('set','delete') or row['type'] not in ('REG_DWORD','REG_SZ','REG_EXPAND_SZ','REG_BINARY','none'): reason='unsupported value'
            elif row['operation']=='delete' and name.lower()!='threaddpcenable': reason='deletion not replayed'
            else: reason=''
            last[key]=(row,reason)
        elif typ=='!service':
            name=r['name']; key=('service',name.lower())
            reason='' if name.lower() in SERVICES and r.get('operation')=='change' and r.get('startup') in ('2','3','4') and 'option' not in r else 'service not allowlisted'
            last[key]=({'kind':'service','name':name,'data':r.get('startup',''),'source':source},reason)
        elif typ=='!scheduledTask':
            p=r['path']; key=('task',p.lower())
            reason='' if r.get('operation')=='disable' and TASKS.search(p) else 'task not allowlisted'
            last[key]=({'kind':'task','path':p,'source':source},reason)
        else:
            skip[typ]+=1
# One explicit numeric command in the baseline is also safe to represent declaratively.
last[('registry',r'hklm\software\microsoft\windows nt\currentversion\multimedia\systemprofile','lazymodetimeout')]=({'kind':'registry','path':r'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile','name':'LazyModeTimeout','type':'REG_DWORD','data':'4294967295','operation':'set','source':'Configuration/base/06-performance.yml'},'')
rows=[]
for row,reason in last.values():
    if reason: skip[reason]+=1
    else:
        if row.get('type')=='REG_DWORD': assert 0<=int(row['data'],0)<=0xffffffff,row
        if row.get('type')=='REG_BINARY': bytes.fromhex(row['data'])
        rows.append(row)
doc={'schema':1,'entries':rows,'excluded':dict(sorted(skip.items()))}
out=ROOT/'Executables/PUPPYTOOL/CuteOS-RepairBaseline.json'
out.write_text(json.dumps(doc,ensure_ascii=True,separators=(',',':'))+'\n',encoding='utf-8')
print(collections.Counter(r['kind'] for r in rows), 'excluded',sum(skip.values()))
