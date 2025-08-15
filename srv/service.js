const cds = require('@sap/cds')

module.exports = cds.service.impl(async function () {
  const { Zertifikat } = this.entities

  // ---- DOWNLOAD: GET .../Zertifikate(ID)/content/$value
  this.on('READ', 'Zertifikate/content', async (req) => {
    const { ID } = req.params[0]
    const row = await cds.run(
      SELECT.one.from(Zertifikat).columns('content','contentType','name').where({ ID })
    )
    if (!row || !row.content) return req.reject(404, 'Kein PDF hinterlegt')
    const buf = Buffer.isBuffer(row.content) ? row.content : Buffer.from(row.content)
    req._.res.setHeader('Content-Type', row.contentType || 'application/pdf')
    const filename = (row.name || 'dokument') + ext(row.contentType)
    req._.res.setHeader('Content-Disposition', `inline; filename="${filename}"`)
    req._.res.end(buf)
    return req.respond()
  })

  // ---- UPLOAD: PUT .../Zertifikate(ID)/content/$value
  this.on('PUT', 'Zertifikate/content', async (req) => {
    const { ID } = req.params[0]
    const ct = (req._.req.headers['content-type'] || '').toLowerCase()
    if (!ct.startsWith('application/pdf')) return req.reject(415, 'Nur application/pdf erlaubt')

    // optional: Limitgröße (z.B. 20 MB)
    const MAX = 20 * 1024 * 1024

    const chunks = []
    let bytes = 0
    await new Promise((resolve, reject) => {
      req._.req.on('data', (c) => {
        bytes += c.length
        if (bytes > MAX) {
          reject(Object.assign(new Error('Datei zu groß'), { status: 413 }))
          return
        }
        chunks.push(c)
      })
      req._.req.on('end', resolve)
      req._.req.on('error', reject)
    })

    const buf = Buffer.concat(chunks)

    // --- PDF-Prüfungen ---
    // 1) Magic Header
    if (buf.length < 5 || buf.slice(0,5).toString('ascii') !== '%PDF-') {
      return req.reject(400, 'Ungültiges PDF: fehlender %PDF-Header')
    }
    // 2) EOF-Marker irgendwo in den letzten ~2 KB
    const tail = buf.slice(Math.max(0, buf.length - 2048)).toString('ascii')
    if (!tail.includes('%%EOF')) {
      return req.reject(400, 'Ungültiges PDF: fehlender %%EOF-Marker')
    }

    // optional: Dateiname aus Query ?name=... oder Content-Disposition lesen
    const qname = req._.req.query?.name
    let upd = { content: buf, contentType: 'application/pdf' }
    if (qname) upd.name = qname

    const ok = await cds.run(UPDATE(Zertifikat, { ID }).set(upd))
    if (!ok) return req.reject(404, 'Zertifikat nicht gefunden')
    return { ID }
  })

  function ext(ct) {
    if (!ct) return ''
    if (ct.includes('pdf')) return '.pdf'
    if (ct.includes('png')) return '.png'
    if (ct.includes('jpeg') || ct.includes('jpg')) return '.jpg'
    return ''
  }

  // Default-Werte zentral
  function ensureValidRange(data = {}) {
    if (!data.validFrom) data.validFrom = new Date().toISOString();
    if (!data.validTo)   data.validTo   = '9999-12-31T23:59:59.000Z';
  }

  // Validierung für Pflichtfelder
  function validateRequiredFields(data, req) {
    const errors = []
    
    if (!data.name || data.name.trim() === '') {
      errors.push('Zertifikatsname ist erforderlich')
    }
    
    if (!data.aussteller || data.aussteller.trim() === '') {
      errors.push('Aussteller ist erforderlich')
    }
    
    if (errors.length > 0) {
      req.reject(400, `Validierungsfehler: ${errors.join(', ')}`)
      return false
    }
    return true
  }

  // Draft-$new auf Zertifikate (wenn FE einen Draft-Placeholder anlegt)
  this.on('NEW', 'Zertifikate', req => {
  const parent = req.params?.[0]
  req.data = req.data || {}
  if (parent?.ID && !req.data.lieferant) {
    req.data.lieferant = { ID: parent.ID }
  }
  req.data.name = req.data.name || 'Neues Zertifikat'
  req.data.aussteller = req.data.aussteller || 'TBD'
  req.data.contentType = req.data.contentType || 'application/pdf'
  ensureValidRange(req.data)
  return req.data
})



  // Direktes CREATE auf /Zertifikate (falls mal genutzt)
  // WICHTIG: Navigations-Create /Lieferanten(...)/zertifikate
  this.before('CREATE', 'Lieferanten.zertifikate', req => {
    const parent = req.params?.[0]
    if (parent?.ID) {
      // *** Entscheidend: Association setzen! ***
      req.data.lieferant = { ID: parent.ID }
      console.log("--------------------------------------" + parent?.ID)
    }
    if (!validateRequiredFields(req.data, req)) return
    ensureValidRange(req.data)
    if (!req.data.contentType) req.data.contentType = 'application/pdf'
  })





  // WICHTIG: Navigations-Create /Lieferanten(...)/zertifikate
  this.before('CREATE','Zertifikate', req => {
    // Falls Frontend (oder Import) Parent als ID mitgibt:
    if (req.data.lieferant_ID && !req.data.lieferant) {
      req.data.lieferant = { ID: req.data.lieferant_ID }
    }
    if (!validateRequiredFields(req.data, req)) return
    ensureValidRange(req.data)
    if (!req.data.contentType) req.data.contentType = 'application/pdf'
  })


  // Zusätzliche Validierung vor UPDATE
  this.before('UPDATE', 'Zertifikate', req => {
    console.log('Before UPDATE Zertifikate:', req.data)
    
    if (req.data.name !== undefined || req.data.aussteller !== undefined) {
      if (!validateRequiredFields(req.data, req)) return
    }
  })

  // Optional: bei CREATE/UPDATE per JSON verhindern, dass etwas anderes als PDF kommt
  this.before(['CREATE','UPDATE'], 'Zertifikate', (req) => {
    if (req.data.content) {
      const buf = Buffer.isBuffer(req.data.content)
        ? req.data.content
        : Buffer.from(req.data.content);
      if (buf.slice(0,5).toString('ascii') !== '%PDF-') {
        req.reject(400, 'Nur echte PDFs erlaubt (content beginnt nicht mit %PDF-)');
      }
      if (req.data.contentType && req.data.contentType.toLowerCase() !== 'application/pdf') {
        req.reject(415, 'contentType muss application/pdf sein');
      }
      req.data.contentType = 'application/pdf';
    }
  })

  // Debug: Nach CREATE/UPDATE loggen
  this.after('CREATE', 'Lieferanten.zertifikate', async (res, req) => {
  const row = await cds.run(SELECT.one.from(Zertifikat).where({ ID: res.ID }))
  console.log('After CREATE child (draft row):', row)
})

// Lauf NACH der Aktivierung eines Lieferanten-Drafts
this.after('draftActivate', 'Lieferanten', async (res, req) => {
  const rows = await cds.run(
    SELECT.from(Zertifikat).columns('ID','IsActiveEntity','lieferant_ID','name','aussteller')
  )
  console.log('After ACTIVATE: active Zertifikate snapshot:', rows)
})


  this.after('UPDATE', 'Zertifikate', (result, req) => {
    console.log('After UPDATE Zertifikate - Result:', result)
  })

  // Debug: READ Events loggen um zu sehen was abgefragt wird
 this.after('READ','Zertifikate',(results,req)=>{
  const where = req?.query?.SELECT?.where
  console.log('READ Zertifikate',
    {count: Array.isArray(results)?results.length:1, where })
})

this.after('READ','Lieferanten.zertifikate', (rows, req) => {
  console.log('READ child rows (joined):', rows)
})


})