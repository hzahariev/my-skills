import PDFKit; import AppKit
let doc = PDFDocument(url: URL(fileURLWithPath: CommandLine.arguments[1]))!
print("pages:", doc.pageCount)
for i in 0..<doc.pageCount { let pg = doc.page(at: i)!; let b = pg.bounds(for: .mediaBox)
  let img = NSImage(size: NSSize(width: b.width*1.3, height: b.height*1.3)); img.lockFocus()
  NSColor.white.set(); NSRect(x:0,y:0,width:b.width*1.3,height:b.height*1.3).fill()
  let ctx = NSGraphicsContext.current!.cgContext; ctx.scaleBy(x:1.3,y:1.3); pg.draw(with: .mediaBox, to: ctx); img.unlockFocus()
  let rep = NSBitmapImageRep(data: img.tiffRepresentation!)!
  try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[2] + "/p\(i+1).png")) }
