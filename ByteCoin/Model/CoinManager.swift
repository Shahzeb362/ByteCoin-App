//
//  CoinManager.swift
//  ByteCoin
//
//  Created by Shahzeb Khan on 11/09/2024.
//  

import Foundation


// Protocol that defines methods for passing data or errors back to the ViewController
protocol CoinManagerDelegate {
    func didUpdatePrice(price: String, currency: String)  // Called when price is fetched successfully
    func didFailWithError(error: Error)                   // Called if there is an error
}

struct CoinManager {
    
    
    // The delegate that will receive updates (usually ViewController)
    var delegate: CoinManagerDelegate?
    
    // API base URL for Bitcoin exchange rate
    let baseURL = "https://rest.coinapi.io/v1/exchangerate/BTC"
    
    // Replace with your own API key from CoinAPI
    let apiKey = "YOUR_API_KEY_HERE"
    
    // List of currencies available in the picker
    let currencyArray = ["AUD","BRL","CAD","CNY","EUR","GBP","HKD","IDR","ILS","INR","JPY","MXN","NOK","NZD","PLN","RON","RUB","SEK","SGD","USD","ZAR"]
    
    
    
    // Function to fetch Bitcoin price for a selected currency
    func getCoinPrice(for currency: String) {
        
        // Create full API URL by combining baseURL, currency, and API key
        let urlString = "\(baseURL)/\(currency)?apikey=\(apiKey)"
        
        // Convert the string into a URL object
        if let url = URL(string: urlString) {
            
            // Create a URLSession with default settings
            let session = URLSession(configuration: .default)
            
            // Create a data task that will fetch data from the API
            let task = session.dataTask(with: url) { (data, response, error) in
                
                // If there's an error, send it back to the delegate
                if error != nil {
                    self.delegate?.didFailWithError(error: error!)
                    return
                }
                
                // If data is received safely
                if let safeData = data {
                    
                    // Try to parse the JSON into a usable value
                    if let bitcoinPrice = self.parseJSON(safeData) {
                        
                        // Format the price to 2 decimal places
                        let priceString = String(format: "%.2f", bitcoinPrice)
                        
                        // Pass the formatted price back to the delegate (ViewController)
                        self.delegate?.didUpdatePrice(price: priceString, currency: currency)
                    }
                }
            }
            
            // Start the network request
            task.resume()
        }
    }
    
    // Function to decode JSON data into a Swift object
    func parseJSON(_ data: Data) -> Double? {
        
        // Create a JSON decoder
        let decoder = JSONDecoder()
        
        do {
            // Try decoding the data into CoinData (your model struct)
            let decodedData = try decoder.decode(CoinData.self, from: data)
            
            // Extract the "rate" value (Bitcoin price)
            let lastPrice = decodedData.rate
            print(lastPrice) // Debugging print
            
            return lastPrice
            
        } catch {
            // If decoding fails, send the error to delegate
            delegate?.didFailWithError(error: error)
            return nil
        }
    }
}
