import Foundation

protocol CoinManagerDelegate: AnyObject {
    func didUpdateCoin(_ coinManager: CoinManager, coin: BitcoinRate)
    func didFailWithError(error: Error)
}

final class CoinManager {

    weak var delegate: CoinManagerDelegate?

    let currencyArray = [
        "AUD", "BRL", "CAD", "CNY", "EUR",
        "GBP", "HKD", "IDR", "ILS", "INR",
        "JPY", "MXN", "NOK", "NZD", "PLN",
        "RON", "RUB", "SEK", "SGD", "USD",
        "ZAR"
    ]

    private let baseURL = "https://rest.coinapi.io/v1/exchangerate/BTC"
    private let apiKey = "831466b5-8b1d-45ab-871e-01ccc4f20507"
    
    typealias BitcoinRates = [BitcoinRate]

    private var cachedRates: BitcoinRates = []

    func decodeRates(from data: Data) throws -> BitcoinRates {
        let decoder = JSONDecoder()
        return try decoder.decode(BitcoinRates.self, from: data)
    }
   
    func loadRatesFromFile(named fileName: String = "BTCData") -> BitcoinRates? {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            print("Failed to load JSON file")
            return nil
        }

        do {
            let rates = try decodeRates(from: data)
            self.cachedRates = rates
            return rates
        } catch {
            print("Failed to decode rates: \(error)")
            return nil
        }
    }

    func findRate(for currency: String) -> BitcoinRate? {
        return cachedRates.first { $0.assetIdQuote == currency }
    }

    func fetchCoinPriceFromFile(for currency: String) {
        if let rate = findRate(for: currency) {
            delegate?.didUpdateCoin(self, coin: rate)
            return
        }

        if let rates = loadRatesFromFile() {
            if let rate = rates.first(where: { $0.assetIdQuote == currency }) {
                delegate?.didUpdateCoin(self, coin: rate)
            } else {
                let error = NSError(
                    domain: "CoinManager",
                    code: 404,
                    userInfo: [NSLocalizedDescriptionKey: "Currency \(currency) not found in local data"]
                )
                delegate?.didFailWithError(error: error)
            }
        } else {
            let error = NSError(
                domain: "CoinManager",
                code: 500,
                userInfo: [NSLocalizedDescriptionKey: "Failed to load local data"]
            )
            delegate?.didFailWithError(error: error)
        }
    }

    func fetchCoinPrice(for currency: String) {
        let urlString = "\(baseURL)/\(currency)?apikey=\(apiKey)"
        performRequest(with: urlString)
    }

    func fetchAllRates() {
        let urlString = "\(baseURL)?apikey=\(apiKey)"
        performRequest(with: urlString)
    }

    private func performRequest(with urlString: String) {
        if let url = URL(string: urlString) {

            let session = URLSession(configuration: .default)

            let task = session.dataTask(with: url) { (data, response, error) in
                if let error = error {
                    self.delegate?.didFailWithError(error: error)
                    return
                }

                if let safeData = data {
                    if let bitcoinRate = self.parseJSON(safeData) {
                        self.delegate?.didUpdateCoin(self, coin: bitcoinRate)
                    }
                }
            }

            task.resume()
        }
    }
    
    private func parseJSON(_ data: Data) -> BitcoinRate? {
        let decoder = JSONDecoder()
        do {
            let decodedData = try decoder.decode(BitcoinRate.self, from: data)
            return decodedData
        } catch {
            delegate?.didFailWithError(error: error)
            return nil
        }
    }
}

