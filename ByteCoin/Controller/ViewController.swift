//
//  ViewController.swift
//  ByteCoin
//
//  Created by Shahzeb Khan on 11/09/2024.
//

import UIKit


class ViewController: UIViewController {
    
    // Outlets connected to UI labels and picker from storyboard
    @IBOutlet weak var bitcoinLabel: UILabel!   // Displays the Bitcoin price
    @IBOutlet weak var currencyLabel: UILabel!  // Displays the selected currency
    @IBOutlet weak var currencyPicker: UIPickerView! // Dropdown for currency selection
    
    
    // Create obj of CoinManager (used with delegate)
    var coinManager = CoinManager()

    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Assign this ViewController as the delegate for coinManager
        coinManager.delegate = self
        
        // Set this ViewController as the data source & delegate of the currency picker
        currencyPicker.dataSource = self
        currencyPicker.delegate = self
    }
}


// MARK: - CoinManagerDelegate

// This extension handles updates when CoinManager fetches data
extension ViewController: CoinManagerDelegate {
    
    
    // Called when price is successfully fetched
    func didUpdatePrice(price: String, currency: String) {
        
        // UI updates must run on the main thread
        DispatchQueue.main.async {
            self.bitcoinLabel.text = price      // Show Bitcoin price
            self.currencyLabel.text = currency  // Show currency code (e.g. USD, EUR)
        }
    }
    
    // Called if fetching data fails
    func didFailWithError(error: Error) {
        print(error) // Print error in console
    }
}



// MARK: - UIPickerView DataSource & Delegate

// This extension manages the currency picker
extension ViewController: UIPickerViewDataSource, UIPickerViewDelegate {
    
    // Number of columns in picker (we only need 1)
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    // Number of rows = total currencies in array
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return coinManager.currencyArray.count
    }
    
    // Show each currency name in the picker row
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return coinManager.currencyArray[row]
    }
    
    // When user selects a currency, fetch Bitcoin price in that currency
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        let selectedCurrency = coinManager.currencyArray[row]
        coinManager.getCoinPrice(for: selectedCurrency)
    }
}
