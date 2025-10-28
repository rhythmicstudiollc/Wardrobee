//
//  TreandingStyleListViewModel.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 25/09/25.
//

import SwiftUI

class TreandingStyleListViewModel: ObservableObject {
   
    @Published var trendingProducts: [AIStylistProductResponse]?
    @Published var isLoading: Bool = false
    @Published var isAnimatingBottomLoader: Bool = false
    var count = 0
    var hasMorePage = false
    var noMoreData = false
    
    
    func aiStylist(url:String,parameters:[String : Any],completion: @escaping () -> Void,failure: @escaping () -> Void){
        if Utility.isInternetAvailable(){
            InspoService.shared.aiStylist(url: url, parameters: parameters) { statusCode, response in
                self.hasMorePage = false
                self.isLoading = false
                if let res = response?.aiStylistResponse{
                    if res.trendingProducts?.isEmpty == false{
                        self.noMoreData = false
                        if self.count == 0{
                            self.trendingProducts = res.trendingProducts
                        }else{
                            if let newItems = res.trendingProducts {
                                if self.trendingProducts == nil {
                                    self.trendingProducts = newItems
                                } else {
                                    self.trendingProducts?.append(contentsOf: newItems)
                                }
                            }
                        }
                    }else{
                        self.noMoreData = true
                    }
                    self.count = res.count ?? 0
                }
                self.isAnimatingBottomLoader = false
                completion()
            } failure: { error in
                self.isLoading = false
                failure()
                print(error)
                Utility.showAlert(message: error, style: .warning)
            }
        }else{
            Utility.showNoInternetConnectionAlertDialog()
        }
    }
}
