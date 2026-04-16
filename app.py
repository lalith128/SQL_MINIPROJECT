from flask import Flask,request,jsonify,send_from_directory
import mysql.connector
import os,decimal,datetime

app=Flask(__name__,static_folder='static')

dbcfg={
    'host':'localhost',
    'user':'root',
    'password':'1234',
    'database':'hospital_db'
}

def getdb():
    return mysql.connector.connect(**dbcfg)

def callproc(nm,args=()):
    cn=getdb()
    cr=cn.cursor(dictionary=True)
    cr.callproc(nm,args)
    rows=[]
    for res in cr.stored_results():
        rows=res.fetchall()
    cn.commit()
    cr.close()
    cn.close()
    for r in rows:
        for k,v in r.items():
            if isinstance(v,decimal.Decimal):
                r[k]=float(v)
            elif isinstance(v,(datetime.date,datetime.datetime)):
                r[k]=str(v)
    return rows

@app.route('/')
def index():
    return send_from_directory('static','index.html')

@app.route('/api/analytics/topdoctors')
def topdocs():
    return jsonify(callproc('sptopdocs'))

@app.route('/api/analytics/revenue')
def revenue():
    return jsonify(callproc('sprevenue'))

@app.route('/api/analytics/diseases')
def diseases():
    return jsonify(callproc('spdiseases'))

@app.route('/api/analytics/visitfreq')
def visitfreq():
    return jsonify(callproc('spvisitfreq'))

@app.route('/api/analytics/docperf')
def docperf():
    return jsonify(callproc('spdocperf'))

@app.route('/api/patients',methods=['GET'])
def getpatients():
    return jsonify(callproc('spgetpat'))

@app.route('/api/patients',methods=['POST'])
def addpatient():
    d=request.json
    r=callproc('spaddpat',(d['name'],d['age'],d['gender']))
    return jsonify(r[0]),201

@app.route('/api/doctors',methods=['GET'])
def getdoctors():
    return jsonify(callproc('spgetdoc'))

@app.route('/api/doctors',methods=['POST'])
def adddoctor():
    d=request.json
    r=callproc('spadddoc',(d['name'],d['specialization']))
    return jsonify(r[0]),201

@app.route('/api/appointments',methods=['GET'])
def getappts():
    return jsonify(callproc('spgetappt'))

@app.route('/api/appointments',methods=['POST'])
def addappt():
    d=request.json
    r=callproc('spaddappt',(d['patient_id'],d['doctor_id'],d['date']))
    return jsonify(r[0]),201

@app.route('/api/treatments',methods=['GET'])
def gettreatments():
    return jsonify(callproc('spgettreat'))

@app.route('/api/treatments',methods=['POST'])
def addtreatment():
    d=request.json
    r=callproc('spaddtreat',(d['patient_id'],d['diagnosis'],d['cost'],d['date']))
    return jsonify(r[0]),201

if __name__=='__main__':
    app.run(debug=True,port=5000)
