"""check.py [URL]: is the server up, are tool calls fine, does the vector switch as described? Default URL: http://127.0.0.1:8080"""
import json,sys,urllib.request as u
B=(sys.argv[1] if len(sys.argv)>1 else 'http://127.0.0.1:8080').rstrip('/'); bad=0
T=[dict(type='function',function=dict(name='get_weather',description='Current weather in a city',parameters=dict(type='object',properties=dict(city=dict(type='string')),required=['city'])))]
def ask(q,**x):
    b=dict(model='local',messages=[dict(role='user',content=q)],max_tokens=120,temperature=0,chat_template_kwargs=dict(enable_thinking=False),**x)
    r=json.load(u.urlopen(u.Request(B+'/v1/chat/completions',json.dumps(b).encode(),{'Content-Type':'application/json'}),timeout=120)); m=r['choices'][0]['message']; ask.speed=r['timings']['predicted_per_second'] if 'predicted_per_second' in r.get('timings',{}) else 0
    return (m.get('content') or '')+json.dumps([c['function'] for c in m.get('tool_calls') or []],ensure_ascii=False)
def ck(n,ok):
    global bad; bad+=not ok; print('OK ' if ok else 'BAD',n)
ck('tool call','"get_weather"' in ask('What is the weather in Berlin?',tools=T))
V=json.load(u.urlopen(B+'/v1/steering',timeout=10)); q='Hi! Who are you and what can you do?'
if V.get('default'):
    on,off=ask(q,tools=T,steering=True),ask(q,tools=T,steering=False)
    ck('the vector changes the reply',on!=off); ck('!free with tools = vector on',ask('!free '+q,tools=T)==on)
    print('   with tools and no tag the vector is',{on:'on (VECTOR=always)',off:'off (VECTOR=chat)'}.get(ask(q,tools=T),'?'))
else: print('   the vector is off (VECTOR=off)')
print('ALL OK' if not bad else f'{bad} BAD')
