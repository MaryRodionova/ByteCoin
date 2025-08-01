import Foundation

struct BitcoinRate: Codable {
    let time: String
    let assetIdBase: String
    let assetIdQuote: String
    let rate: Double

    enum CodingKeys: String, CodingKey {
        case time
        case assetIdBase = "asset_id_base"
        case assetIdQuote = "asset_id_quote"
        case rate
    }
}

extension BitcoinRate {

    var formattedRate: String {
        if rate > 10000 {
            return String(format: "%.0f", rate)
        } else if rate > 100 {
            return String(format: "%.2f", rate)
        } else {
            return String(format: "%.4f", rate)
        }
    }
}
