import { useState, useEffect } from 'react';
import { supabase, Sale, SaleItem } from '../lib/supabase';
import { Receipt, Calendar, DollarSign, TrendingUp, ChevronDown, ChevronUp } from 'lucide-react';

interface SaleWithItems extends Sale {
  items?: SaleItem[];
}

export default function SalesView() {
  const [sales, setSales] = useState<SaleWithItems[]>([]);
  const [expandedSale, setExpandedSale] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);
  const [dateFilter, setDateFilter] = useState('today');

  useEffect(() => {
    fetchSales();
  }, [dateFilter]);

  const fetchSales = async () => {
    try {
      let query = supabase
        .from('sales')
        .select('*')
        .order('created_at', { ascending: false });

      const now = new Date();
      let startDate: Date;

      switch (dateFilter) {
        case 'today':
          startDate = new Date(now.setHours(0, 0, 0, 0));
          break;
        case 'week':
          startDate = new Date(now.setDate(now.getDate() - 7));
          break;
        case 'month':
          startDate = new Date(now.setMonth(now.getMonth() - 1));
          break;
        default:
          startDate = new Date(0);
      }

      if (dateFilter !== 'all') {
        query = query.gte('created_at', startDate.toISOString());
      }

      const { data, error } = await query;

      if (error) throw error;
      setSales(data || []);
    } catch (error) {
      console.error('Error fetching sales:', error);
    } finally {
      setLoading(false);
    }
  };

  const fetchSaleItems = async (saleId: string) => {
    try {
      const { data, error } = await supabase
        .from('sale_items')
        .select('*')
        .eq('sale_id', saleId);

      if (error) throw error;

      setSales(sales.map(sale =>
        sale.id === saleId ? { ...sale, items: data || [] } : sale
      ));
    } catch (error) {
      console.error('Error fetching sale items:', error);
    }
  };

  const toggleSaleDetails = (saleId: string) => {
    if (expandedSale === saleId) {
      setExpandedSale(null);
    } else {
      setExpandedSale(saleId);
      const sale = sales.find(s => s.id === saleId);
      if (sale && !sale.items) {
        fetchSaleItems(saleId);
      }
    }
  };

  const calculateStats = () => {
    const totalRevenue = sales.reduce((sum, sale) => sum + sale.total_amount, 0);
    const totalTransactions = sales.length;
    const averageTransaction = totalTransactions > 0 ? totalRevenue / totalTransactions : 0;
    const totalTax = sales.reduce((sum, sale) => sum + (sale.tax_amount || 0), 0);

    return { totalRevenue, totalTransactions, averageTransaction, totalTax };
  };

  const stats = calculateStats();

  if (loading) {
    return (
      <div className="flex items-center justify-center h-64">
        <div className="text-lg text-gray-600">Loading sales data...</div>
      </div>
    );
  }

  return (
    <div className="space-y-6">
      <div>
        <h2 className="text-3xl font-bold text-gray-900">Sales History</h2>
        <p className="text-gray-600 mt-1">View and analyze your sales transactions</p>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
        <div className="bg-gradient-to-br from-blue-500 to-blue-600 rounded-xl shadow-md p-6 text-white">
          <div className="flex items-center justify-between mb-2">
            <div className="text-sm opacity-90">Total Revenue</div>
            <DollarSign size={24} className="opacity-80" />
          </div>
          <div className="text-3xl font-bold">${stats.totalRevenue.toFixed(2)}</div>
        </div>

        <div className="bg-gradient-to-br from-green-500 to-green-600 rounded-xl shadow-md p-6 text-white">
          <div className="flex items-center justify-between mb-2">
            <div className="text-sm opacity-90">Transactions</div>
            <Receipt size={24} className="opacity-80" />
          </div>
          <div className="text-3xl font-bold">{stats.totalTransactions}</div>
        </div>

        <div className="bg-gradient-to-br from-amber-500 to-amber-600 rounded-xl shadow-md p-6 text-white">
          <div className="flex items-center justify-between mb-2">
            <div className="text-sm opacity-90">Avg. Transaction</div>
            <TrendingUp size={24} className="opacity-80" />
          </div>
          <div className="text-3xl font-bold">${stats.averageTransaction.toFixed(2)}</div>
        </div>

        <div className="bg-gradient-to-br from-purple-500 to-purple-600 rounded-xl shadow-md p-6 text-white">
          <div className="flex items-center justify-between mb-2">
            <div className="text-sm opacity-90">Total Tax</div>
            <DollarSign size={24} className="opacity-80" />
          </div>
          <div className="text-3xl font-bold">${stats.totalTax.toFixed(2)}</div>
        </div>
      </div>

      <div className="bg-white rounded-xl shadow-sm border border-gray-200 p-6">
        <div className="flex items-center justify-between mb-6">
          <div className="flex items-center gap-2 text-gray-700">
            <Calendar size={20} />
            <span className="font-medium">Filter by date:</span>
          </div>
          <select
            value={dateFilter}
            onChange={(e) => setDateFilter(e.target.value)}
            className="px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent"
          >
            <option value="today">Today</option>
            <option value="week">Last 7 Days</option>
            <option value="month">Last 30 Days</option>
            <option value="all">All Time</option>
          </select>
        </div>

        {sales.length === 0 ? (
          <div className="text-center py-12">
            <Receipt size={48} className="mx-auto text-gray-400 mb-3" />
            <p className="text-gray-600 text-lg">No sales found</p>
            <p className="text-gray-500 text-sm mt-1">Start selling to see transactions here</p>
          </div>
        ) : (
          <div className="space-y-3">
            {sales.map((sale) => (
              <div key={sale.id} className="border border-gray-200 rounded-lg overflow-hidden">
                <button
                  onClick={() => toggleSaleDetails(sale.id)}
                  className="w-full bg-gray-50 hover:bg-gray-100 transition-colors p-4 flex items-center justify-between"
                >
                  <div className="flex items-center gap-4">
                    <div className="bg-blue-100 p-2 rounded-lg">
                      <Receipt className="text-blue-600" size={24} />
                    </div>
                    <div className="text-left">
                      <div className="font-semibold text-gray-900">{sale.sale_number}</div>
                      <div className="text-sm text-gray-600">
                        {new Date(sale.created_at).toLocaleString()}
                      </div>
                    </div>
                  </div>
                  <div className="flex items-center gap-4">
                    <div className="text-right">
                      <div className="font-bold text-gray-900 text-lg">
                        ${sale.total_amount.toFixed(2)}
                      </div>
                      <div className="text-xs text-gray-600 capitalize">
                        {sale.payment_method}
                      </div>
                    </div>
                    {expandedSale === sale.id ? (
                      <ChevronUp className="text-gray-400" size={20} />
                    ) : (
                      <ChevronDown className="text-gray-400" size={20} />
                    )}
                  </div>
                </button>

                {expandedSale === sale.id && (
                  <div className="p-4 bg-white border-t border-gray-200">
                    {!sale.items ? (
                      <div className="text-center text-gray-500 py-4">Loading items...</div>
                    ) : sale.items.length === 0 ? (
                      <div className="text-center text-gray-500 py-4">No items found</div>
                    ) : (
                      <>
                        <div className="space-y-2 mb-4">
                          {sale.items.map((item) => (
                            <div
                              key={item.id}
                              className="flex items-center justify-between py-2 border-b border-gray-100 last:border-0"
                            >
                              <div className="flex-1">
                                <div className="font-medium text-gray-900">{item.product_name}</div>
                                <div className="text-sm text-gray-600">
                                  ${item.unit_price.toFixed(2)} × {item.quantity}
                                </div>
                              </div>
                              <div className="font-semibold text-gray-900">
                                ${item.subtotal.toFixed(2)}
                              </div>
                            </div>
                          ))}
                        </div>

                        <div className="border-t border-gray-200 pt-3 space-y-2">
                          <div className="flex justify-between text-gray-600">
                            <span>Subtotal:</span>
                            <span>${(sale.total_amount - (sale.tax_amount || 0)).toFixed(2)}</span>
                          </div>
                          {sale.tax_amount > 0 && (
                            <div className="flex justify-between text-gray-600">
                              <span>Tax:</span>
                              <span>${sale.tax_amount.toFixed(2)}</span>
                            </div>
                          )}
                          {sale.discount_amount > 0 && (
                            <div className="flex justify-between text-gray-600">
                              <span>Discount:</span>
                              <span>-${sale.discount_amount.toFixed(2)}</span>
                            </div>
                          )}
                          <div className="flex justify-between text-lg font-bold text-gray-900 pt-2 border-t border-gray-200">
                            <span>Total:</span>
                            <span>${sale.total_amount.toFixed(2)}</span>
                          </div>
                        </div>

                        {sale.notes && (
                          <div className="mt-3 p-3 bg-gray-50 rounded-lg">
                            <div className="text-xs text-gray-600 mb-1">Notes:</div>
                            <div className="text-sm text-gray-900">{sale.notes}</div>
                          </div>
                        )}
                      </>
                    )}
                  </div>
                )}
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
