"""Generate a shareable dashboard from the validated report CSV."""
import csv
from pathlib import Path
import matplotlib.pyplot as plt
from matplotlib.ticker import StrMethodFormatter
root=Path(__file__).parent
with (root/'payer_reconciliation.csv').open() as f:
    rows=list(csv.DictReader(f))
def total(key): return sum(float(r[key]) for r in rows)
bg='#101827'; panel='#1a2638'; white='#f2f6fc'; muted='#a8b7cc'; teal='#42d3a2'; orange='#ffb45c'; violet='#a792fa'
plt.rcParams.update({'text.color':white,'axes.labelcolor':muted,'xtick.color':muted,'ytick.color':muted,'font.family':'DejaVu Sans','font.size':11,'text.parse_math':False,'axes.facecolor':panel})
fig=plt.figure(figsize=(13,8),facecolor=bg)
fig.text(.05,.94,'Healthcare claims | Payment integrity',fontsize=25,fontweight='bold')
fig.text(.05,.90,'Payer reconciliation • Synthetic training dataset • USD',color=muted,fontsize=12)
claims=total('total_claims'); match=total('matched_claims'); gross=total('gross_discrepancy_amount')
for x,label,value,note in zip([.05,.28,.51,.74],['Claim references','Matched rate','Gross discrepancy','Require review'],[f'{claims:.0f}',f'{match/claims:.1%}',f'${gross:,.0f}',f'{(claims-total("exact_matches"))/claims:.1%}'],['Across both systems','9 of 17 claims','Comparable claims only','14 of 17 claims']):
    a=fig.add_axes([x,.72,.21,.14]);a.set_xticks([]);a.set_yticks([])
    for s in a.spines.values(): s.set_visible(False)
    a.text(.08,.78,label,color=muted,transform=a.transAxes,fontsize=11);a.text(.08,.36,value,color=white,transform=a.transAxes,fontsize=26,fontweight='bold');a.text(.08,.12,note,color=muted,transform=a.transAxes,fontsize=9)
a=fig.add_axes([.05,.31,.36,.36]);a.set_title('Claim match status',loc='left',fontweight='bold',pad=12);vals=[match,total('billing_only_claims'),total('payment_only_claims')]
a.pie(vals,colors=[teal,orange,violet],startangle=90,wedgeprops={'width':.31,'edgecolor':panel},autopct=lambda p:f'{p:.1f}%',pctdistance=.84,textprops={'fontsize':10,'color':bg,'fontweight':'bold'});a.text(0,0,'17\nclaims',ha='center',va='center',fontsize=20,fontweight='bold');a.legend(['Matched (9)','Billing only (4)','Payment only (4)'],loc='lower center',bbox_to_anchor=(.5,-.15),ncol=3,fontsize=8,frameon=False)
b=fig.add_axes([.54,.34,.4,.30]);b.set_title('Known financial discrepancies by payer',loc='left',fontweight='bold',pad=12)
names=[r['payer_name'].replace(' Health','').replace(' Benefits','').replace(' Care','').replace(' Mutual','').replace(' Shield','') for r in rows];under=[float(r['total_underpayment_amount']) for r in rows];over=[float(r['total_overpayment_amount']) for r in rows];b.barh(names,under,color=orange,label='Underpayment');b.barh(names,over,left=under,color=violet,label='Overpayment');b.invert_yaxis();b.xaxis.set_major_formatter(StrMethodFormatter('${x:,.0f}'));b.set_xlim(0,1100)
for s in b.spines.values():s.set_visible(False)
for y,(u,o) in enumerate(zip(under,over)):
    b.text(u+o+20,y,f'${u+o:,.0f}',va='center',fontsize=10)
b.legend(loc='lower center',bbox_to_anchor=(.5,-.32),ncol=2,frameon=False,fontsize=9)
fig.text(.05,.18,'Management takeaway',fontsize=14,fontweight='bold',color=teal)
fig.text(.05,.13,'8 unmatched claims + 3 matched with missing amounts + 3 discrepancies = 14 to review.',fontsize=12)
fig.text(.05,.09,'Zero gross discrepancy does not imply resolved claims. Harbor and Prairie have no comparable amounts.',color=muted,fontsize=10)
fig.text(.05,.045,'Known net difference: -$150 (net overpayment). Gross discrepancy: $1,750. Neither is a confirmed loss.',color=muted,fontsize=10)
fig.savefig(root/'dashboard.png',dpi=160,facecolor=bg)
fig.savefig(root/'dashboard.svg',facecolor=bg,metadata={'Date':None})
