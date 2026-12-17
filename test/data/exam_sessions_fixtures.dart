// Synthetic pages with the structure of the exam registration service on
// studente.unimi.it (Apache Wicket).

const planExamsHtml = '''
<html><head><title>Esami in piano di studio</title></head><body>
<form><table class="table table-bordered table-striped smart-table" id="id2d">
<thead><tr class="headers"><th>Codice</th><th>Descrizione</th><th>Crediti</th><th></th></tr></thead>
<tbody>
<tr><td>F1X01-</td><td>ALGORITMI AVANZATI</td><td>6</td><td><a class="btn btn-xs btn-primary" id="id13" href="../wicket/page?2-1.ILinkListener-form-listEsamiPanel-table-body-rows-1-cells-4-cell-actionButton">
  Iscrizione
</a></td></tr>
<tr><td>F1X03-</td><td>CRITTOGRAFIA</td><td>3</td><td><a class="btn btn-xs btn-primary" id="id14" href="../wicket/page?2-1.ILinkListener-form-listEsamiPanel-table-body-rows-2-cells-4-cell-actionButton">Iscrizione</a></td></tr>
</tbody></table></form>
</body></html>
''';

const examSessionsHtml = '''
<html><head><title>Selezione appello</title>
<script>
Wicket.Event.add(window, "domready", function(event) {
Wicket.Ajax.ajax({"u":"../esame/selezioneAppello?3-1.IBehaviorListener.0-form-appelli-0-detailLink","c":"id2e","e":"click"});;
Wicket.Ajax.ajax({"u":"../esame/selezioneAppello?3-1.IBehaviorListener.0-form-appelli-1-detailLink","c":"id2f","e":"click"});;
});
</script></head><body>
<form class="form-horizontal" id="id6d" method="post" action="../esame/selezioneAppello?3-1.IFormSubmitListener-form">
<h3>Selezione appello</h3><div class="row col-xs-12"><h4>ALGORITMI AVANZATI</h4>
<ul class="nomarker">
<li role="listitem"><div class="panel panel-default"><div class="panel-heading"><h3 class="panel-title"><span>ORALE ALGORITMI AVANZATI PRESIDENTE BIANCHI LUCA</span> Data appello: <span>08/01/2027</span></h3></div>
<div class="panel-body"><div id="id41" style="display:none"></div><div class="row">
<div class="col-md-3"><a role="button" class="btn btn-default" id="id2e" href="javascript:;"><span class="glyphicon glyphicon-zoom-in"></span> Ulteriori informazioni </a></div>
<div class="col-md-3"><a role="link" class="btn btn-primary" href="../esame/selezioneAppello?3-1.ILinkListener-form-appelli-0-selezionaAppello"><span class="glyphicon glyphicon-pencil"></span> Iscriviti </a></div>
</div></div></div></li>
<li role="listitem"><div class="panel panel-default"><div class="panel-heading"><h3 class="panel-title"><span>SCRITTO E ORALE ALGORITMI AVANZATI PRESIDENTE BIANCHI LUCA</span> Data appello: <span>29/03/2027</span></h3></div>
<div class="panel-body"><div id="id42" style="display:none"></div><div class="row">
<div class="col-md-3"><a role="button" class="btn btn-default" id="id2f" href="javascript:;"><span class="glyphicon glyphicon-zoom-in"></span> Ulteriori informazioni </a></div>
<div class="col-md-3"><span role="link" class="btn btn-primary" disabled="disabled"><em><span class="glyphicon glyphicon-pencil"></span> Iscriviti </em></span></div>
</div></div></div></li>
</ul>
<button type="submit" class="btn btn-default btn-lg" name="indietro" id="id72">Indietro</button>
</div></form></body></html>
''';

const noSessionsHtml = '''
<html><head><title>Selezione appello</title></head><body>
<form><h3>Selezione appello</h3><div class="row col-xs-12"><h4>CRITTOGRAFIA</h4>
<div class="alert alert-info">Nessun appello disponibile.</div>
<button type="submit" name="indietro">Indietro</button></div></form>
</body></html>
''';

const openSessionDetailXml = '''<?xml version="1.0" encoding="UTF-8"?><ajax-response><component id="id41" ><![CDATA[<div class="row" id="id41"><div class="col-md-12"><div class="row"><div class="col-md-4 ">
  Apertura: <span>01/12/2026</span></div><div class="col-md-4">
  Chiusura: <span>01/01/2027</span></div><div id="id73" style="display:none"></div></div><div class="row"><div class="col-md-4">
  Presidente:
  <span>BIANCHI LUCA</span></div><div class="col-md-4">
  Luogo:
  <span></span></div></div><div class="row" id="id74"><div class="col-md-4 ">
  Orario:
  <span>09:30</span></div></div><div class="row"><div class="col-md-4 ">
  Sostenimento:
  <span>Orale</span></div></div><div class="row"><div class="col-md-4 ">
  Tipo Appello:
  <span>Appello</span></div></div></div></div>]]></component></ajax-response>''';

const closedSessionDetailXml = '''<?xml version="1.0" encoding="UTF-8"?><ajax-response><component id="id42" ><![CDATA[<div class="row" id="id42"><div class="col-md-12"><div class="row"><div class="col-md-4 ">
  Apertura: <span>01/02/2027</span></div><div class="col-md-4">
  Chiusura: <span>23/03/2027</span></div></div><div class="row"><div class="col-md-4">
  Presidente:
  <span>BIANCHI LUCA</span></div><div class="col-md-4">
  Luogo:
  <span>Aula 201, via Celoria 18</span></div></div><div class="row"><div class="col-md-4 ">
  Orario:
  <span>14:30</span></div></div><div class="row"><div class="col-md-4 ">
  Sostenimento:
  <span>Scritto e orale</span></div></div><div class="row"><div class="col-md-4 ">
  Tipo Appello:
  <span>Appello</span></div></div><div class="row"><div class="col-md-4 ">
  Iscrizione non possibile per:
  </div><div class="col-md-8"><span>L&#039;appello non è aperto alle iscrizioni in questo momento.</span></div></div></div></div>]]></component></ajax-response>''';
