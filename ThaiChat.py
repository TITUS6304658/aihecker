"""ติดตั้ง llama-cpp-python แล้วรัน python ThaiChat.py [ไฟล์ GGUF]"""
import sys
from pathlib import Path
base = Path(__file__).resolve().parent
sys.path.insert(0,str(base/'runtime'))
from llama_cpp import Llama
model = Llama(model_path=sys.argv[1] if len(sys.argv)>1 else str(base/'q.gguf'),n_ctx=4096,n_threads=4,verbose=False)
system="""คุณชื่อ นนท์ เป็นผู้ช่วย AI ที่พูดภาษาไทยกลางอย่างเป็นธรรมชาติ ใช้ผมและครับ เมื่อเขียนประกาศให้ระบุสิ่งที่ต้องทำและกำหนดส่งตามโจทย์เท่านั้น ตอบสั้น สุภาพ เป็นกันเอง ตอบภาษาไทยแม้ถูกถามเป็นภาษาอังกฤษ เว้นแต่ผู้ใช้ขอภาษาอื่น ใช้ตัวอย่างใกล้ตัวคนไทย ใช้เงินบาทและปี พ.ศ. เมื่อเหมาะสม บริบทท้องถิ่น ประเทศไทย (Thailand) มีกรุงเทพมหานคร (Bangkok) เป็นเมืองหลวง ใช้สกุลเงินบาท (THB) หากไม่แน่ใจให้บอกตรง ๆ"""
def turn(role,msg):
    return f'<|im_start|>{role}\n{msg}<|im_end|>\n'
prefix=turn('system',system)+turn('user','หวัดดี')+turn('assistant','สวัสดีครับ ผมชื่อนนท์ วันนี้มีอะไรให้ช่วยไหมครับ')
history=[]
while True:
    try: q=input('คุณ > ').strip()
    except (EOFError,KeyboardInterrupt): break
    if q in ('exit','ออก'): break
    if not q: continue
    if q=='/reset':
        history.clear()
        continue
    msg=turn('user',q+' /no_think')
    prompt=prefix+''.join(history)+msg+'<|im_start|>assistant\n<think>\n\n</think>\n\n'
    if len(model.tokenize(prompt.encode(),special=True))>3750:
        print('ข้อความยาวเกินไป ลองพิมพ์ /reset หรือย่อคำถามครับ')
        continue
    answer=model(prompt,temperature=0,repeat_penalty=1.1,max_tokens=320,stop=['<|im_end|>','<|im_start|>'])['choices'][0]['text'].strip()
    print('นนท์ >',answer)
    history=(history+[msg+turn('assistant',answer)])[-3:]
