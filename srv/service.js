const cds = require('@sap/cds')

module.exports = cds.service.impl(async function () {
  const { Zertifikat } = this.entities

  // Download: GET /.../Zertifikate(ID)/content/$value
  this.on('READ', 'Zertifikate/content', async (req) => {
    const { ID } = req.params[0]
    const db = await cds.connect.to('db')
    const rows = await db.run(
      SELECT.one.from(Zertifikat).columns('content', 'contentType', 'name').where({ ID })
    )
    if (!rows || !rows.content) return req.reject(404, 'Kein Inhalt gefunden')

    // Stream response
    const stream = Buffer.isBuffer(rows.content)
      ? rows.content
      : Buffer.from(rows.content)
    req._.res.setHeader('Content-Type', rows.contentType || 'application/octet-stream')
    // sinnvolle Download-Datei
    const filename = (rows.name || 'datei') + (extFor(rows.contentType) || '')
    req._.res.setHeader('Content-Disposition', `inline; filename="${filename}"`)
    req._.res.end(stream)
    return req.respond() // verhindert doppelte Antwort
  })

  // Upload: PUT /.../Zertifikate(ID)/content/$value
  this.on('PUT', 'Zertifikate/content', async (req) => {
    const { ID } = req.params[0]
    const chunks = []
    await new Promise((resolve, reject) => {
      req._.req.on('data', (c) => chunks.push(c))
      req._.req.on('end', resolve)
      req._.req.on('error', reject)
    })
    const buffer = Buffer.concat(chunks)
    const ct = req._.req.headers['content-type'] || 'application/octet-stream'

    const db = await cds.connect.to('db')
    const exists = await db.run(SELECT.one.from(Zertifikat).where({ ID }))
    if (!exists) return req.reject(404, 'Zertifikat nicht gefunden')

    await db.run(
      UPDATE(Zertifikat, { ID }).set({ content: buffer, contentType: ct })
    )
    return { ID }
  })

  // Helfer für Dateiendung
  function extFor(ct) {
    if (!ct) return ''
    if (ct.includes('pdf')) return '.pdf'
    if (ct.includes('png')) return '.png'
    if (ct.includes('jpeg') || ct.includes('jpg')) return '.jpg'
    return ''
  }
})
