import { useState } from 'react';
import { Package, ShoppingCart, Receipt, BarChart3 } from 'lucide-react';
import InventoryView from './components/InventoryView';
import POSView from './components/POSView';
import SalesView from './components/SalesView';

type View = 'inventory' | 'pos' | 'sales';

function App() {
  const [currentView, setCurrentView] = useState<View>('pos');

  return (
    <div className="min-h-screen bg-gradient-to-br from-gray-50 to-gray-100">
      <nav className="bg-white border-b border-gray-200 shadow-sm">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="flex items-center justify-between h-16">
            <div className="flex items-center gap-3">
              <div className="bg-blue-600 p-2 rounded-lg">
                <BarChart3 className="text-white" size={28} />
              </div>
              <div>
                <h1 className="text-xl font-bold text-gray-900">StockFlow POS</h1>
                <p className="text-xs text-gray-600">Inventory & Sales Management</p>
              </div>
            </div>

            <div className="flex gap-2">
              <button
                onClick={() => setCurrentView('pos')}
                className={`flex items-center gap-2 px-4 py-2 rounded-lg font-medium transition-all ${
                  currentView === 'pos'
                    ? 'bg-blue-600 text-white shadow-md'
                    : 'text-gray-700 hover:bg-gray-100'
                }`}
              >
                <ShoppingCart size={20} />
                <span className="hidden sm:inline">POS</span>
              </button>

              <button
                onClick={() => setCurrentView('inventory')}
                className={`flex items-center gap-2 px-4 py-2 rounded-lg font-medium transition-all ${
                  currentView === 'inventory'
                    ? 'bg-blue-600 text-white shadow-md'
                    : 'text-gray-700 hover:bg-gray-100'
                }`}
              >
                <Package size={20} />
                <span className="hidden sm:inline">Inventory</span>
              </button>

              <button
                onClick={() => setCurrentView('sales')}
                className={`flex items-center gap-2 px-4 py-2 rounded-lg font-medium transition-all ${
                  currentView === 'sales'
                    ? 'bg-blue-600 text-white shadow-md'
                    : 'text-gray-700 hover:bg-gray-100'
                }`}
              >
                <Receipt size={20} />
                <span className="hidden sm:inline">Sales</span>
              </button>
            </div>
          </div>
        </div>
      </nav>

      <main className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        {currentView === 'inventory' && <InventoryView />}
        {currentView === 'pos' && <POSView />}
        {currentView === 'sales' && <SalesView />}
      </main>
    </div>
  );
}

export default App;
