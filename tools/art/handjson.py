"""assets/people/hand.json: which way every finger joint bends, and the grips worked out by grips.py."""
import json, os; import handkit as K
P = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/people/hand.json'; old = json.load(open(P)) if os.path.exists(P) else {}
json.dump(dict(axis=[[round(float(x), 4) for x in a] for a in K.hand()['axis']], pos=[[round(float(x), 4) for x in a] for a in K.hand()['pos']], grips=old.get('grips', {})), open(P, 'w'), separators=(',', ':')); print('ok')
