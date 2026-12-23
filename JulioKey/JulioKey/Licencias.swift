import Foundation
import CryptoKit

struct Aviso: LocalizedError {
    let mensaje: String
    init(_ texto: String) { mensaje = texto }
    var errorDescription: String? { mensaje }
}

enum Licencias {
    static let inicio = 1_735_689_600
    static let letras = Array("0123456789ABCDEFGHJKMNPQRSTVWXYZ")
    static func hoy(_ fecha: Date) -> Int { (Int(fecha.timeIntervalSince1970) - inicio) / 86400 }
    static func fecha(_ dia: Int) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "es_ES")
        f.timeZone = TimeZone(secondsFromGMT: 0)
        f.dateFormat = "dd/MM/yyyy"
        return f.string(from: Date(timeIntervalSince1970: Double(inicio + dia * 86400)))
    }
    static func compacto(_ s: String) -> String {
        s.uppercased().filter { !$0.isWhitespace && $0 != "-" }
    }
    static func dispositivo(_ texto: String) throws -> [UInt8] {
        let hex = Array(compacto(texto))
        guard hex.count == 8, hex.allSatisfy({ "0123456789ABCDEF".contains($0) }) else {
            throw Aviso("Usa 8 caracteres del 0 al 9 o de la A a la F.")
        }
        return try stride(from: 0, to: 8, by: 2).map { i in
            guard let byte = UInt8(String(hex[i...i+1]), radix: 16) else { throw Aviso("Código incorrecto.") }
            return byte
        }
    }
    static func firma(_ cabecera: [UInt8], _ id: [UInt8], _ secreto: Data) throws -> [UInt8] {
        guard secreto.count == 32 else { throw Aviso("Archivo privado incorrecto.") }
        let mac = HMAC<SHA256>.authenticationCode(for: Data(cabecera + id), using: SymmetricKey(data: secreto))
        return Array(mac.prefix(6))
    }
    static func emitir(_ id: [UInt8], dias: Int, secreto: Data, ahora: Date = Date(),
                       serie: UInt16 = UInt16.random(in: .min ... .max)) throws -> String {
        let base = hoy(ahora)
        guard dias >= 0, base >= 0, dias <= 65534 - base else { throw Aviso("Vigencia fuera de rango.") }
        let fin = dias == 0 ? 65535 : base + dias
        let cab = [UInt8(fin >> 8), UInt8(fin & 255), UInt8(serie >> 8), UInt8(serie & 255)]
        let bytes = cab + (try firma(cab, id, secreto))
        var texto = ""
        for pos in 0..<16 {
            var n = 0
            for bit in (pos*5)..<(pos*5+5) {
                n = n * 2 + Int((bytes[bit/8] >> (7-bit%8)) & 1)
            }
            if pos > 0 && pos % 4 == 0 { texto.append("-") }
            texto.append(letras[n])
        }
        return texto
    }
    static func decodificar(_ texto: String) throws -> [UInt8] {
        let chars = compacto(texto).replacingOccurrences(of: "O", with: "0")
            .replacingOccurrences(of: "I", with: "1").replacingOccurrences(of: "L", with: "1")
        guard chars.count == 16 else { throw Aviso("La clave debe tener 16 caracteres.") }
        var bytes = [UInt8](repeating: 0, count: 10)
        var bit = 0
        for c in chars {
            guard let n = letras.firstIndex(of: c) else { throw Aviso("Hay caracteres incorrectos en la clave.") }
            for shift in (0...4).reversed() {
                bytes[bit/8] |= UInt8((n >> shift) & 1) << (7-bit%8)
                bit += 1
            }
        }
        return bytes
    }
    static func verificar(_ id: [UInt8], clave: String, secreto: Data, ahora: Date = Date()) throws -> String {
        let bytes = try decodificar(clave)
        let esperado = try firma(Array(bytes.prefix(4)), id, secreto)
        var diferencia: UInt8 = 0
        for i in 0..<6 { diferencia |= esperado[i] ^ bytes[i+4] }
        guard diferencia == 0 else { throw Aviso("Clave no válida para este dispositivo.") }
        let dia = Int(bytes[0])*256 + Int(bytes[1])
        let serie = String(format: "%04X", Int(bytes[2])*256 + Int(bytes[3]))
        let vence = dia == 65535 ? "Permanente" : "\(fecha(dia)) · 00:00 UTC"
        let expirada = dia != 65535 && inicio + dia * 86400 < Int(ahora.timeIntervalSince1970)
        return "\(expirada ? "Vencida" : "Vigente") · Serie \(serie)\n\(vence)"
    }
}
