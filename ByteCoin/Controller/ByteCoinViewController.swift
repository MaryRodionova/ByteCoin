import UIKit

final class ByteCoinViewController: UIViewController {

    private let coinManager = CoinManager()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "ByteCoin"
        label.font = .systemFont(ofSize: 40, weight: .light)
        label.textColor = UIColor(resource: .title)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let currencyContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 0.5, green: 0.7, blue: 0.7, alpha: 0.3)
        view.layer.cornerRadius = 25
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let bitcoinIconView: UIView = {
        let bitcoinImageView = UIImageView()
        bitcoinImageView.image = UIImage(systemName: "bitcoinsign.circle.fill")
        bitcoinImageView.tintColor = UIColor(resource: .icon)
        bitcoinImageView.contentMode = .scaleAspectFit
        bitcoinImageView.translatesAutoresizingMaskIntoConstraints = false
        return bitcoinImageView
    }()

    private lazy var courseLabel: UILabel = {
        let courseLabel = UILabel()
        courseLabel.text = "..."
        courseLabel.textAlignment = .right
        courseLabel.backgroundColor = .clear
        courseLabel.textColor = UIColor(resource: .title)
        courseLabel.font = .systemFont(ofSize: 25, weight: .regular)
        courseLabel.layer.cornerRadius = 5
        courseLabel.clipsToBounds = true
        courseLabel.translatesAutoresizingMaskIntoConstraints = false
        return courseLabel
    }()

    private let currencyLabel: UILabel = {
        let label = UILabel()
        label.text = "USD"
        label.font = .systemFont(ofSize: 30, weight: .light)
        label.textColor = UIColor(resource: .title)
        label.textAlignment = .right
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let pickerView: UIPickerView = {
        let picker = UIPickerView()
        picker.tintColor = UIColor(resource: .title)
        picker.translatesAutoresizingMaskIntoConstraints = false
        return picker
    }()

    override func viewDidLoad() {
        super.viewDidLoad()

        coinManager.delegate = self

        loadInitialData()
        addSubviews()
        setupConstraints()

        setupUI()
    }

    private func setupUI() {
        view.backgroundColor = UIColor(resource: .background)
        setupPicker()
    }

    private func setupPicker() {
        pickerView.delegate = self
        pickerView.dataSource = self
        
        if let usdIndex = coinManager.currencyArray.firstIndex(of: "USD") {
            pickerView.selectRow(usdIndex, inComponent: 0, animated: false)
        }
    }

    private func loadInitialData() {
        _ = coinManager.loadRatesFromFile()
        coinManager.fetchCoinPriceFromFile(for: "USD")
    }

    private func loadCoinPrice(for currency: String, useAPI: Bool = false) {
        if useAPI {
            coinManager.fetchCoinPrice(for: currency)
        } else {
            coinManager.fetchCoinPriceFromFile(for: currency)
        }
    }
}

// MARK: - CoinManagerDelegate

extension ByteCoinViewController: CoinManagerDelegate {
    func didUpdateCoin(_ coinManager: CoinManager, coin: BitcoinRate) {
        DispatchQueue.main.async {
            self.courseLabel.text = coin.formattedRate
            self.currencyLabel.text = coin.assetIdQuote
        }
    }

    func didFailWithError(error: any Error) {
        DispatchQueue.main.async {
            self.courseLabel.text = "Error"
            print("Error: \(error.localizedDescription)")

            let alert = UIAlertController(
                title: "Error",
                message: error.localizedDescription,
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            self.present(alert, animated: true)
        }
    }
}

// MARK: - UIPickerViewDataSource

extension ByteCoinViewController: UIPickerViewDataSource {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }

    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return coinManager.currencyArray.count
    }
}

// MARK: - UIPickerViewDelegate

extension ByteCoinViewController: UIPickerViewDelegate {
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return coinManager.currencyArray[row]
    }
    
    func pickerView(_ pickerView: UIPickerView, rowHeightForComponent component: Int) -> CGFloat {
        return 40
    }

    func pickerView(
        _ pickerView: UIPickerView,
        viewForRow row: Int,
        forComponent component: Int,
        reusing view: UIView?
    ) -> UIView {
        let label = UILabel()
        label.text = coinManager.currencyArray[row]
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 20, weight: .light)
        label.textColor = UIColor(resource: .title)
        return label
    }

    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        let selectedCurrency = coinManager.currencyArray[row]
        
        loadCoinPrice(for: selectedCurrency, useAPI: false)
    }
}

// MARK: - Setup Constraints

private extension ByteCoinViewController {

    func addSubviews() {
        view.addSubview(titleLabel)
        view.addSubview(currencyContainerView)
        currencyContainerView.addSubview(bitcoinIconView)
        currencyContainerView.addSubview(courseLabel)
        currencyContainerView.addSubview(currencyLabel)
        view.addSubview(pickerView)
    }
    
    func setupConstraints() {
        NSLayoutConstraint.activate(
            [
                titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 50),
                titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

                currencyContainerView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 30),
                currencyContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
                currencyContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
                currencyContainerView.heightAnchor.constraint(equalToConstant: 100),

                bitcoinIconView.leadingAnchor.constraint(equalTo: currencyContainerView.leadingAnchor, constant: 20),
                bitcoinIconView.centerYAnchor.constraint(equalTo: currencyContainerView.centerYAnchor),
                bitcoinIconView.widthAnchor.constraint(equalToConstant: 70),
                bitcoinIconView.heightAnchor.constraint(equalToConstant: 70),

                courseLabel.leadingAnchor.constraint(equalTo: bitcoinIconView.trailingAnchor, constant: 20),
                courseLabel.trailingAnchor.constraint(equalTo: currencyLabel.leadingAnchor, constant: -20),
                courseLabel.centerYAnchor.constraint(equalTo: currencyContainerView.centerYAnchor),

                currencyLabel.trailingAnchor.constraint(equalTo: currencyContainerView.trailingAnchor, constant: -20),
                currencyLabel.centerYAnchor.constraint(equalTo: currencyContainerView.centerYAnchor),

                pickerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                pickerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                pickerView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
                pickerView.heightAnchor.constraint(equalToConstant: 216)
            ]
        )
    }
}
  
